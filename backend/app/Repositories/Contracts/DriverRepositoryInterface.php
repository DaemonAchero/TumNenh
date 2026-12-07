<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

interface DriverRepositoryInterface
{
    /**
     * @return array<int, array>
     */
    public function all(?string $status = null): array;

    public function find(string $id): ?array;

    public function accept(string $jobId, string $driverId, string $driverName): ?array;

    public function advance(string $jobId): ?array;

    /**
     * @return array{today: float, week: float, total: float, completed: int, jobs: array<int, array>}
     */
    public function earnings(string $driverId): array;

    public function isOnline(string $driverId): bool;

    public function setOnline(string $driverId, bool $online): bool;
}
