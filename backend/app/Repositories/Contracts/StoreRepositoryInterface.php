<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

interface StoreRepositoryInterface
{
    /**
     * @return array{items: array<int, array>, total: int}
     */
    public function paginate(array $filters = [], int $perPage = 20, int $page = 1): array;

    public function findByNo(string $storeNo): ?array;

    /**
     * @return array<int, array>
     */
    public function products(string $storeNo): array;

    public function findProduct(string $storeNo, string $productId): ?array;
}
