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

final class OwnerStoreController extends Controller
{
    use ResolvesOwnerStore;

    public function __construct(private readonly StoreRepositoryInterface $stores) {}

    public function show(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $store = $this->stores->findByNo($storeNo);

        if ($store === null) {
            return ApiResponse::error('Linked store not found in the dataset.', 'not_found', 404);
        }

        $store['is_open'] = $this->isOpen($storeNo);

        return ApiResponse::ok($store);
    }

    public function update(Request $request): JsonResponse
    {
        return ApiResponse::notImplemented(
            'Store profile update',
        );
    }

    public function setStatus(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $data = $request->validate([
            'is_open' => ['required', 'boolean'],
        ]);

        LocalStore::mutate('store_status', static function (array $map) use ($storeNo, $data): array {
            $map[$storeNo] = (bool) $data['is_open'];

            return $map;
        });

        return ApiResponse::ok([
            'store_no' => $storeNo,
            'is_open' => (bool) $data['is_open'],
        ]);
    }

    private function isOpen(string $storeNo): bool
    {
        $map = LocalStore::read('store_status');

        return (bool) ($map[$storeNo] ?? true);
    }
}
