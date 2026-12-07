<?php

declare(strict_types=1);

namespace App\Http\Middleware;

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
            return response()->json([
                'ok' => false,
                'error' => [
                    'code' => 'unauthenticated',
                    'message' => 'Authentication required.',
                    'details' => [],
                ],
            ], 401);
        }

        if ($roles !== [] && ! in_array($user->role, $roles, true)) {
            return response()->json([
                'ok' => false,
                'error' => [
                    'code' => 'forbidden',
                    'message' => 'This endpoint is not available for your role.',
                    'details' => ['role' => $user->role, 'required' => $roles],
                ],
            ], 403);
        }

        return $next($request);
    }
}
