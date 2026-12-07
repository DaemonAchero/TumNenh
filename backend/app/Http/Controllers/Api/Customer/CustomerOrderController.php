<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Customer;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\OrderStatus;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

final class CustomerOrderController extends Controller
{
    public function __construct(
        private readonly OrderRepositoryInterface $orders,
        private readonly StoreRepositoryInterface $stores,
    ) {}

    public function index(Request $request): JsonResponse
    {
        return ApiResponse::ok($this->orders->all(null, $request->user()->id));
    }

    /**
     * Server-side price recalculation. The client sends product ids and
     * quantities only; prices always come from the catalog.
     */
    public function quote(Request $request): JsonResponse
    {
        $data = $request->validate([
            'store_no' => ['required', 'string'],
            'items' => ['required', 'array', 'min:1', 'max:50'],
            'items.*.product_id' => ['required', 'string'],
            'items.*.quantity' => ['required', 'integer', 'min:1', 'max:50'],
        ]);

        [$store, $lines] = $this->priceLines($data['store_no'], $data['items']);

        $subtotal = round((float) array_sum(array_column($lines, 'total')), 2);
        $fee = round((float) config('tumnenh.delivery_fee', 0.75), 2);

        return ApiResponse::ok([
            'store_no' => $store['store_no'],
            'store_name' => $store['name'],
            'items' => $lines,
            'subtotal' => $subtotal,
            'delivery_fee' => $fee,
            'total' => round($subtotal + $fee, 2),
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'store_no' => ['required', 'string'],
            'items' => ['required', 'array', 'min:1', 'max:50'],
            'items.*.product_id' => ['required', 'string'],
            'items.*.quantity' => ['required', 'integer', 'min:1', 'max:50'],
            'address' => ['required', 'string', 'max:255'],
            'note' => ['nullable', 'string', 'max:255'],
            'payment_method' => ['nullable', Rule::in(['Cash', 'ABA Pay', 'Wing'])],
        ]);

        [$store, $lines] = $this->priceLines($data['store_no'], $data['items']);

        $subtotal = round((float) array_sum(array_column($lines, 'total')), 2);
        $fee = round((float) config('tumnenh.delivery_fee', 0.75), 2);
        $user = $request->user();

        $order = $this->orders->create([
            'store_no' => $store['store_no'],
            'store_name' => $store['name'],
            'customer_id' => $user->id,
            'customer_name' => $user->name,
            'customer_phone' => $user->phone,
            'address' => $data['address'],
            'items' => $lines,
            'subtotal' => $subtotal,
            'delivery_fee' => $fee,
            'total' => round($subtotal + $fee, 2),
            'note' => $data['note'] ?? null,
            'payment_method' => $data['payment_method'] ?? 'Cash',
        ]);

        return ApiResponse::ok($order, status: 201);
    }

    public function show(Request $request, string $order): JsonResponse
    {
        $row = $this->orders->find($order);

        if ($row === null || $row['customer_id'] !== $request->user()->id) {
            return ApiResponse::error('Order not found.', 'not_found', 404);
        }

        return ApiResponse::ok($row);
    }

    public function cancel(Request $request, string $order): JsonResponse
    {
        $row = $this->orders->find($order);

        if ($row === null || $row['customer_id'] !== $request->user()->id) {
            return ApiResponse::error('Order not found.', 'not_found', 404);
        }

        if ($row['status'] !== OrderStatus::PENDING) {
            return ApiResponse::error(
                'Only pending orders can be cancelled from the app.',
                'invalid_transition',
                422,
            );
        }

        return ApiResponse::ok($this->orders->cancel($order));
    }

    /**
     * @return array{0: array, 1: array<int, array>}
     */
    private function priceLines(string $storeNo, array $items): array
    {
        $store = $this->stores->findByNo($storeNo);

        if ($store === null) {
            throw ValidationException::withMessages(['store_no' => 'Unknown store.']);
        }

        $lines = [];

        foreach ($items as $item) {
            $product = $this->stores->findProduct($storeNo, (string) $item['product_id']);

            if ($product === null) {
                throw ValidationException::withMessages([
                    'items' => "Product {$item['product_id']} is not on this store's menu.",
                ]);
            }

            $quantity = (int) $item['quantity'];

            $lines[] = [
                'product_id' => $product['id'],
                'name' => $product['name'],
                'quantity' => $quantity,
                'unit_price' => $product['price'],
                'total' => round((float) $product['price'] * $quantity, 2),
            ];
        }

        return [$store, $lines];
    }
}
