<?php

declare(strict_types=1);

namespace App\Repositories\Supabase;

use App\Repositories\Contracts\UserRepositoryInterface;
use App\Repositories\Supabase\Concerns\NotWired;
use App\Support\AuthUser;

final class SupabaseUserRepository implements UserRepositoryInterface
{
    use NotWired;

    public function all(): array
    {
        $this->notWired();
    }

    public function find(string $id): ?AuthUser
    {
        $this->notWired();
    }

    public function findByPhone(string $phone): ?AuthUser
    {
        $this->notWired();
    }

    public function verifyPassword(string $phone, string $password): ?AuthUser
    {
        $this->notWired();
    }

    public function create(array $attributes): AuthUser
    {
        $this->notWired();
    }

    public function update(string $id, array $attributes): ?AuthUser
    {
        $this->notWired();
    }
}
