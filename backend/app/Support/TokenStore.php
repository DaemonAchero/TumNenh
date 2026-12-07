<?php

declare(strict_types=1);

namespace App\Support;

/**
 * Opaque bearer tokens persisted in storage/app/local/tokens.json.
 *
 * Skeleton-grade on purpose: no DB, no Sanctum migrations. Replace with Sanctum
 * when the Supabase schema lands; the middleware contract stays identical.
 */
final class TokenStore
{
    public static function issue(AuthUser $user): string
    {
        $token = bin2hex(random_bytes(24));
        $ttl = (int) config('tumnenh.token_ttl_hours', 720);

        LocalStore::mutate('tokens', function (array $tokens) use ($token, $user, $ttl): array {
            $tokens[$token] = [
                'user_id' => $user->id,
                'expires_at' => now()->addHours($ttl)->toIso8601String(),
            ];

            return $tokens;
        });

        return $token;
    }

    public static function resolve(string $token): ?array
    {
        $tokens = LocalStore::read('tokens');
        $row = $tokens[$token] ?? null;

        if ($row === null) {
            return null;
        }

        if (isset($row['expires_at']) && now()->greaterThan($row['expires_at'])) {
            self::revoke($token);

            return null;
        }

        return $row;
    }

    public static function revoke(string $token): void
    {
        LocalStore::mutate('tokens', function (array $tokens) use ($token): array {
            unset($tokens[$token]);

            return $tokens;
        });
    }
}
