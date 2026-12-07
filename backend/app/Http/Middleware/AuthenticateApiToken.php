<?php

declare(strict_types=1);

namespace App\Http\Middleware;

use App\Repositories\Contracts\UserRepositoryInterface;
use App\Support\ApiResponse;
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
            return ApiResponse::error('Missing bearer token.', 'unauthenticated', 401);
        }

        $row = TokenStore::resolve($token);

        if ($row === null) {
            return ApiResponse::error('Invalid or expired token.', 'unauthenticated', 401);
        }

        $user = $this->users->find((string) $row['user_id']);

        if ($user === null) {
            return ApiResponse::error('User no longer exists.', 'unauthenticated', 401);
        }

        $request->setUserResolver(static fn () => $user);
        $request->attributes->set('auth_token', $token);

        return $next($request);
    }
}
