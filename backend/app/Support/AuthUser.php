<?php

declare(strict_types=1);

namespace App\Support;

/**
 * Minimal authenticated principal attached to the request by
 * AuthenticateApiToken. Deliberately not Eloquent: the JSON data source has no
 * database, and the Supabase repository will hydrate the same shape.
 */
final readonly class AuthUser
{
    public function __construct(
        public string $id,
        public string $name,
        public string $phone,
        public string $role,
        public ?string $storeNo = null,
    ) {}

    public static function fromArray(array $row): self
    {
        return new self(
            id: (string) $row['id'],
            name: (string) $row['name'],
            phone: (string) $row['phone'],
            role: (string) $row['role'],
            storeNo: isset($row['store_no']) ? (string) $row['store_no'] : null,
        );
    }

    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'phone' => $this->phone,
            'role' => $this->role,
            'store_no' => $this->storeNo,
        ];
    }
}
