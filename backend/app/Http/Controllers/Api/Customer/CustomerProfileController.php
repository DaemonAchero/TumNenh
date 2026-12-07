<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Customer;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\UserRepositoryInterface;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class CustomerProfileController extends Controller
{
    public function __construct(private readonly UserRepositoryInterface $users) {}

    public function show(Request $request): JsonResponse
    {
        return ApiResponse::ok($request->user()->toArray());
    }

    public function update(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:120'],
        ]);

        $user = $this->users->update($request->user()->id, ['name' => $data['name']]);

        if ($user === null) {
            return ApiResponse::error('Profile not found.', 'not_found', 404);
        }

        return ApiResponse::ok($user->toArray());
    }
}
