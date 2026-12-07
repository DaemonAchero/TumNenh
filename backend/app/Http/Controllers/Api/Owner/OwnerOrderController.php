<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner;

use App\Http\Controllers\Api\Owner\Concerns\ResolvesOwnerStore;
use App\Http\Controllers\Controller;
use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\OrderStatus;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

final class OwnerOrderController extends Controller
{
    use ResolvesOwnerStore;

    public function __construct(private readonly OrderRepositoryInterface $orders) {}

    public function index(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $orders = $this->orders->all($storeNo);
        $status = $request->query('status');

        if (is_string($status) && $status !== '') {
            $orders = array_values(array_filter(
                $orders,
                static fn (array $order): bool => (string) $order['status'] === $status,
            ));
        }

        return ApiResponse::ok($orders, [
            'store_no' => $storeNo,
            'active' => count(array_filter(
                $orders,
                static fn (array $order): bool => OrderStatus::isActive((string) $order['status']),
            )),
        ]);
    }

    public function show(Request $request, string $order): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);
        $row = $this->orders->find($order);

        if ($row === null || $storeNo === null || $row['store_no'] !== $storeNo) {
            return ApiResponse::error('Order not found.', 'not_found', 404);
        }

        return ApiResponse::ok($row);
    }

    public function updateStatus(Request $request, string $order): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);
        $data = $request->validate([
            'status' => ['required', Rule::in(OrderStatus::ALL)],
        ]);

        $row = $this->orders->find($order);

        if ($row === null || $storeNo === null || $row['store_no'] !== $storeNo) {
            return ApiResponse::error('Order not found.', 'not_found', 404);
        }

        if (! OrderStatus::ownerCanTransition((string) $row['status'], (string) $data['status'])) {
            return ApiResponse::error(
                "Cannot move an order from {$row['status']} to {$data['status']}.",
                'invalid_transition',
                422,
            );
        }

        return ApiResponse::ok($this->orders->updateStatus($order, (string) $data['status']));
    }
}
