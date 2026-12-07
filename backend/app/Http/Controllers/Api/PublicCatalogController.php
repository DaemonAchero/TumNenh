<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class PublicCatalogController extends Controller
{
    public function __construct(private readonly StoreRepositoryInterface $stores) {}

    /**
     * GET /api/v1/catalog/stores?q=&tag=&sort=distance|rating|name&page=&per_page=
     */
    public function stores(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 20), 1), 50);
        $page = max((int) $request->query('page', 1), 1);

        $result = $this->stores->paginate(
            [
                'q' => (string) $request->query('q', ''),
                'tag' => (string) $request->query('tag', ''),
                'sort' => (string) $request->query('sort', 'distance'),
            ],
            $perPage,
            $page,
        );

        return ApiResponse::ok($result['items'], [
            'page' => $page,
            'per_page' => $perPage,
            'total' => $result['total'],
            'pages' => (int) ceil($result['total'] / $perPage),
        ]);
    }

    public function store(string $storeNo): JsonResponse
    {
        $store = $this->stores->findByNo($storeNo);

        if ($store === null) {
            return ApiResponse::error('Store not found.', 'not_found', 404);
        }

        return ApiResponse::ok($store);
    }

    public function menu(string $storeNo): JsonResponse
    {
        $store = $this->stores->findByNo($storeNo);

        if ($store === null) {
            return ApiResponse::error('Store not found.', 'not_found', 404);
        }

        return ApiResponse::ok($this->stores->products($storeNo), [
            'store_no' => $storeNo,
            'store_name' => $store['name'],
        ]);
    }
}
