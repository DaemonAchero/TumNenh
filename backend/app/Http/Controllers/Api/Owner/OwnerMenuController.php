<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner;

use App\Http\Controllers\Api\Owner\Concerns\ResolvesOwnerStore;
use App\Http\Controllers\Controller;
use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\LocalStore;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class OwnerMenuController extends Controller
{
    use ResolvesOwnerStore;

    public function __construct(private readonly StoreRepositoryInterface $stores) {}

    public function index(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $status = LocalStore::read('product_status');

        $products = array_map(static function (array $product) use ($status): array {
            return [
                ...$product,
                'is_available' => (bool) ($status[(string) $product['id']] ?? true),
            ];
        }, $this->stores->products($storeNo));

        return ApiResponse::ok($products, ['store_no' => $storeNo]);
    }

    /**
     * Menu writes stay closed while the catalog is the read-only dataset.
     * These endpoints exist so the mobile client already targets the right URLs.
     */
    public function store(Request $request): JsonResponse
    {
        return ApiResponse::notImplemented('Menu item creation');
    }

    public function update(Request $request, string $product): JsonResponse
    {
        return ApiResponse::notImplemented('Menu item update');
    }

    public function destroy(string $product): JsonResponse
    {
        return ApiResponse::notImplemented('Menu item deletion');
    }

    public function setAvailability(Request $request, string $product): JsonResponse
    {
        $data = $request->validate([
            'is_available' => ['required', 'boolean'],
        ]);

        LocalStore::mutate('product_status', static function (array $map) use ($product, $data): array {
            $map[$product] = (bool) $data['is_available'];

            return $map;
        });

        return ApiResponse::ok([
            'product_id' => $product,
            'is_available' => (bool) $data['is_available'],
        ]);
    }
}
