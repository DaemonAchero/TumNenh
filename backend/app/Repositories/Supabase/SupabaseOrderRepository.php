<?php

declare(strict_types=1);

namespace App\Repositories\Supabase;

use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Repositories\Supabase\Concerns\NotWired;

final class SupabaseOrderRepository implements OrderRepositoryInterface
{
    use NotWired;

    public function all(?string $storeNo = null, ?string $customerId = null): array
    {
        $this->notWired();
    }

    public function find(string $id): ?array
    {
        $this->notWired();
    }

    public function create(array $payload): array
    {
        $this->notWired();
    }

    public function updateStatus(string $id, string $status, ?string $driverName = null): ?array
    {
        $this->notWired();
    }

    public function cancel(string $id): ?array
    {
        $this->notWired();
    }
}
