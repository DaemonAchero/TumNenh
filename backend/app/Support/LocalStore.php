<?php

declare(strict_types=1);

namespace App\Support;

use RuntimeException;

/**
 * File-backed JSON storage with exclusive locks.
 *
 * Everything writable in the skeleton (users, tokens, orders, jobs, addresses)
 * lives under storage/app/local so the repository dataset stays untouched and
 * the whole state can be dropped by deleting one folder.
 */
final class LocalStore
{
    public static function read(string $name, array $default = []): array
    {
        $path = self::path($name);

        if (! is_file($path)) {
            return $default;
        }

        $decoded = json_decode((string) file_get_contents($path), true);

        return is_array($decoded) ? $decoded : $default;
    }

    public static function write(string $name, array $data): void
    {
        $path = self::path($name);
        $dir = dirname($path);

        if (! is_dir($dir) && ! mkdir($dir, 0775, true) && ! is_dir($dir)) {
            throw new RuntimeException("Cannot create {$dir}");
        }

        $encoded = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);

        if ($encoded === false) {
            throw new RuntimeException("Cannot encode {$name} as JSON");
        }

        file_put_contents($path, $encoded, LOCK_EX);
    }

    /**
     * Read-modify-write under an exclusive lock.
     *
     * @param  callable(array): array  $mutator
     */
    public static function mutate(string $name, callable $mutator, array $default = []): array
    {
        $path = self::path($name);
        $dir = dirname($path);

        if (! is_dir($dir) && ! mkdir($dir, 0775, true) && ! is_dir($dir)) {
            throw new RuntimeException("Cannot create {$dir}");
        }

        $handle = fopen($path, 'c+');

        if ($handle === false) {
            throw new RuntimeException("Cannot open {$path}");
        }

        try {
            flock($handle, LOCK_EX);

            $raw = stream_get_contents($handle);
            $data = $raw ? json_decode($raw, true) : null;

            if (! is_array($data)) {
                $data = $default;
            }

            $data = $mutator($data);
            $encoded = json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES);

            if ($encoded === false) {
                throw new RuntimeException("Cannot encode {$name} as JSON");
            }

            ftruncate($handle, 0);
            rewind($handle);
            fwrite($handle, $encoded);
            fflush($handle);

            return $data;
        } finally {
            flock($handle, LOCK_UN);
            fclose($handle);
        }
    }

    private static function path(string $name): string
    {
        $base = rtrim((string) config('tumnenh.local_path'), '/\\');

        return $base.DIRECTORY_SEPARATOR.pathinfo($name, PATHINFO_FILENAME).'.json';
    }
}
