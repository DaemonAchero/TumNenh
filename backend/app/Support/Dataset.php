<?php

declare(strict_types=1);

namespace App\Support;

use RuntimeException;

/**
 * Read-only access to the bundled store dataset.
 *
 * The file stays exactly as shipped (972 stores, Khmer fields already corrupted
 * upstream as `?`). Presentation cleanup happens in the repositories so the raw
 * dataset is never mutated.
 */
final class Dataset
{
    private static ?array $stores = null;

    private static ?array $index = null;

    public static function path(): string
    {
        return rtrim((string) config('tumnenh.dataset_path'), '/\\')
            .DIRECTORY_SEPARATOR.'stores.json';
    }

    public static function stores(): array
    {
        if (self::$stores !== null) {
            return self::$stores;
        }

        $path = self::path();

        if (! is_file($path)) {
            throw new RuntimeException("Store dataset not found at {$path}");
        }

        $decoded = json_decode(
            (string) file_get_contents($path),
            true,
            512,
            JSON_THROW_ON_ERROR,
        );

        return self::$stores = $decoded['stores'] ?? [];
    }

    public static function index(): array
    {
        if (self::$index !== null) {
            return self::$index;
        }

        $index = [];

        foreach (self::stores() as $store) {
            $storeNo = (string) ($store['store_no'] ?? '');

            if ($storeNo !== '') {
                $index[$storeNo] = $store;
            }
        }

        return self::$index = $index;
    }

    public static function find(string $storeNo): ?array
    {
        return self::index()[$storeNo] ?? null;
    }

    public static function count(): int
    {
        return count(self::stores());
    }
}
