<?php

declare(strict_types=1);

namespace App\Repositories\Supabase;

use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Repositories\Supabase\Concerns\NotWired;

final class SupabaseDriverRepository implements DriverRepositoryInterface
{
    use NotWired;

    public function all(?string $status = null): array
    {
        $this->notWired();
    }

    public function find(string $id): ?array
    {
        $this->notWired();
    }

    public function accept(string $jobId, string $driverId, string $driverName): ?array
    {
        $this->notWired();
    }

    public function advance(string $jobId): ?array
    {
        $this->notWired();
    }

    public function earnings(string $driverId): array
    {
        $this->notWired();
    }

    public function isOnline(string $driverId): bool
    {
        $this->notWired();
    }

    public function setOnline(string $driverId, bool $online): bool
    {
        $this->notWired();
    }
}
