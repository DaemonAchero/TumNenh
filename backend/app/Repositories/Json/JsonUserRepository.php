<?php

declare(strict_types=1);

namespace App\Repositories\Json;

use App\Repositories\Contracts\UserRepositoryInterface;
use App\Support\AuthUser;
use App\Support\LocalStore;
use Illuminate\Support\Facades\Hash;

final class JsonUserRepository implements UserRepositoryInterface
{
    public function all(): array
    {
        return array_map(
            static fn (array $row): AuthUser => AuthUser::fromArray($row),
            $this->rows(),
        );
    }

    public function find(string $id): ?AuthUser
    {
        foreach ($this->all() as $user) {
            if ($user->id === $id) {
                return $user;
            }
        }

        return null;
    }

    public function findByPhone(string $phone): ?AuthUser
    {
        $needle = $this->normalizePhone($phone);

        foreach ($this->all() as $user) {
            if ($this->normalizePhone($user->phone) === $needle) {
                return $user;
            }
        }

        return null;
    }

    public function verifyPassword(string $phone, string $password): ?AuthUser
    {
        $needle = $this->normalizePhone($phone);

        foreach ($this->rows() as $row) {
            if ($this->normalizePhone((string) ($row['phone'] ?? '')) !== $needle) {
                continue;
            }

            $hash = (string) ($row['password_hash'] ?? '');

            if ($hash !== '' && Hash::check($password, $hash)) {
                return AuthUser::fromArray($row);
            }

            return null;
        }

        return null;
    }

    public function create(array $attributes): AuthUser
    {
        $row = [
            'id' => 'u-'.($attributes['role'] ?? 'user').'-'.bin2hex(random_bytes(4)),
            'name' => (string) $attributes['name'],
            'phone' => (string) $attributes['phone'],
            'role' => (string) $attributes['role'],
            'store_no' => $attributes['store_no'] ?? null,
            'password_hash' => (string) ($attributes['password_hash'] ?? ''),
            'created_at' => now()->toIso8601String(),
        ];

        LocalStore::mutate('users', static fn (array $rows): array => [...$rows, $row], $this->seed());

        return AuthUser::fromArray($row);
    }

    public function update(string $id, array $attributes): ?AuthUser
    {
        $updated = null;

        $allowed = array_intersect_key($attributes, array_flip(['name', 'phone', 'store_no']));

        LocalStore::mutate('users', function (array $rows) use ($id, $allowed, &$updated): array {
            foreach ($rows as $index => $row) {
                if ((string) ($row['id'] ?? '') !== $id) {
                    continue;
                }

                $rows[$index] = array_merge($row, $allowed);
                $updated = AuthUser::fromArray($rows[$index]);
            }

            return $rows;
        }, $this->seed());

        return $updated;
    }

    /**
     * Local writes win; the shipped seed is the fallback so a fresh clone works.
     *
     * @return array<int, array>
     */
    private function rows(): array
    {
        $local = LocalStore::read('users');

        return $local !== [] ? $local : $this->seed();
    }

    /**
     * @return array<int, array>
     */
    private function seed(): array
    {
        $path = rtrim((string) config('tumnenh.dataset_path'), '/\\')
            .DIRECTORY_SEPARATOR.'users.json';

        if (! is_file($path)) {
            return [];
        }

        $decoded = json_decode((string) file_get_contents($path), true);

        return is_array($decoded) ? ($decoded['users'] ?? []) : [];
    }

    private function normalizePhone(string $phone): string
    {
        return preg_replace('/[\s\-()]+/', '', $phone) ?? $phone;
    }
}
