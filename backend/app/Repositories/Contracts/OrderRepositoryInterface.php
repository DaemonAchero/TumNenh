<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

interface OrderRepositoryInterface
{
    /**
     * @return array<int, array>
     */
    public function all(?string $storeNo = null, ?string $customerId = null): array;

    public function find(string $id): ?array;

    public function create(array $payload): array;

    public function updateStatus(string $id, string $status, ?string $driverName = null): ?array;

    public function cancel(string $id): ?array;
}
