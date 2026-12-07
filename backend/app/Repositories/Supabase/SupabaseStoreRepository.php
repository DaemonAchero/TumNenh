<?php

declare(strict_types=1);

namespace App\Repositories\Supabase;

use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Repositories\Supabase\Concerns\NotWired;

final class SupabaseStoreRepository implements StoreRepositoryInterface
{
    use NotWired;

    public function paginate(array $filters = [], int $perPage = 20, int $page = 1): array
    {
        $this->notWired();
    }

    public function findByNo(string $storeNo): ?array
    {
        $this->notWired();
    }

    public function products(string $storeNo): array
    {
        $this->notWired();
    }

    public function findProduct(string $storeNo, string $productId): ?array
    {
        $this->notWired();
    }
}
