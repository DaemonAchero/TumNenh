<?php

declare(strict_types=1);

namespace App\Http\Middleware;

use App\Support\ApiResponse;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * `role:customer`, `role:owner`, `role:driver` guard. Runs after
 * AuthenticateApiToken so the user resolver is always present.
 */
class EnsureUserRole
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();

        if ($user === null) {
            return ApiResponse::error('Authentication required.', 'unauthenticated', 401);
        }

        if ($roles !== [] && ! in_array($user->role, $roles, true)) {
            return ApiResponse::error(
                'This endpoint is not available for your role.',
                'forbidden',
                403,
                ['role' => $user->role, 'required' => $roles],
            );
        }

        return $next($request);
    }
}
