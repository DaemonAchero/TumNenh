<?php

declare(strict_types=1);

namespace App\Http\Middleware;

use App\Repositories\Contracts\UserRepositoryInterface;
use App\Support\TokenStore;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Resolves `Authorization: Bearer <token>` to an AuthUser and exposes it through
 * `$request->user()`. Keeps the skeleton dependency-free while preserving the
 * Laravel user-resolver contract the team already knows.
 */
class AuthenticateApiToken
{
    public function __construct(private readonly UserRepositoryInterface $users) {}

    public function handle(Request $request, Closure $next): Response
    {
        $token = $request->bearerToken();

        if ($token === null) {
            return response()->json([
                'ok' => false,
                'error' => [
                    'code' => 'unauthenticated',
                    'message' => 'Missing bearer token.',
                    'details' => [],
                ],
            ], 401);
        }

        $row = TokenStore::resolve($token);

        if ($row === null) {
            return response()->json([
                'ok' => false,
                'error' => [
                    'code' => 'unauthenticated',
                    'message' => 'Invalid or expired token.',
                    'details' => [],
                ],
            ], 401);
        }

        $user = $this->users->find((string) $row['user_id']);

        if ($user === null) {
            return response()->json([
                'ok' => false,
                'error' => [
                    'code' => 'unauthenticated',
                    'message' => 'User no longer exists.',
                    'details' => [],
                ],
            ], 401);
        }

        $request->setUserResolver(static fn () => $user);
        $request->attributes->set('auth_token', $token);

        return $next($request);
    }
}
