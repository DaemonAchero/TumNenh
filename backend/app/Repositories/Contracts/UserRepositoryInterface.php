<?php

declare(strict_types=1);

namespace App\Repositories\Contracts;

use App\Support\AuthUser;

interface UserRepositoryInterface
{
    /**
     * @return array<int, AuthUser>
     */
    public function all(): array;

    public function find(string $id): ?AuthUser;

    public function findByPhone(string $phone): ?AuthUser;

    public function verifyPassword(string $phone, string $password): ?AuthUser;

    public function create(array $attributes): AuthUser;

    public function update(string $id, array $attributes): ?AuthUser;
}
