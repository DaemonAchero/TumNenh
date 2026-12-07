<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner;

use App\Http\Controllers\Api\Owner\Concerns\ResolvesOwnerStore;
use App\Http\Controllers\Controller;
use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class OwnerPromotionController extends Controller
{
    use ResolvesOwnerStore;

    public function __construct(private readonly StoreRepositoryInterface $stores) {}

    public function index(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $store = $this->stores->findByNo($storeNo);

        if ($store === null) {
            return ApiResponse::error('Linked store not found.', 'not_found', 404);
        }

        return ApiResponse::ok($store['promotions'] ?? []);
    }

    public function store(Request $request): JsonResponse
    {
        return ApiResponse::notImplemented('Promotion creation');
    }
}
