<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\UserRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\TokenStore;
use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

final class AuthController extends Controller
{
    public function __construct(private readonly UserRepositoryInterface $users) {}

    public function register(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:120'],
            'phone' => [
                'required',
                'string',
                'max:30',
                function (string $attribute, mixed $value, Closure $fail): void {
                    if ($this->users->findByPhone((string) $value) !== null) {
                        $fail('This phone number is already registered.');
                    }
                },
            ],
            'password' => ['required', 'string', 'min:8', 'max:72'],
            'role' => ['required', Rule::in(['customer', 'owner', 'driver'])],
            'store_no' => ['nullable', 'string', 'max:64'],
        ]);

        $user = $this->users->create([
            'name' => $data['name'],
            'phone' => $data['phone'],
            'role' => $data['role'],
            'store_no' => $data['store_no'] ?? null,
            'password_hash' => Hash::make($data['password']),
        ]);

        return ApiResponse::ok([
            'token' => TokenStore::issue($user),
            'user' => $user->toArray(),
        ], status: 201);
    }

    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string'],
            'password' => ['required', 'string'],
        ]);

        $user = $this->users->verifyPassword($data['phone'], $data['password']);

        if ($user === null) {
            return ApiResponse::error('Invalid phone or password.', 'invalid_credentials', 401);
        }

        return ApiResponse::ok([
            'token' => TokenStore::issue($user),
            'user' => $user->toArray(),
        ]);
    }

    /**
     * Demo OTP: any phone, code = tumnenh.otp_demo_code. Creates a customer on
     * first use so the mobile flow can be exercised without a database.
     */
    public function verifyOtp(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:30'],
            'code' => ['required', 'string'],
        ]);

        if ($data['code'] !== (string) config('tumnenh.otp_demo_code')) {
            return ApiResponse::error('Incorrect verification code.', 'invalid_otp', 422);
        }

        $user = $this->users->findByPhone($data['phone'])
            ?? $this->users->create([
                'name' => 'TumNenh Customer',
                'phone' => $data['phone'],
                'role' => 'customer',
                'password_hash' => Hash::make(bin2hex(random_bytes(8))),
            ]);

        return ApiResponse::ok([
            'token' => TokenStore::issue($user),
            'user' => $user->toArray(),
        ]);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $data = $request->validate([
            'phone' => ['required', 'string', 'max:30'],
        ]);

        return ApiResponse::ok(
            ['phone' => $data['phone']],
            ['note' => 'SMS delivery is a bone. Use the demo OTP code locally.'],
        );
    }

    public function me(Request $request): JsonResponse
    {
        return ApiResponse::ok($request->user()->toArray());
    }

    public function logout(Request $request): JsonResponse
    {
        $token = (string) $request->attributes->get('auth_token', '');

        if ($token !== '') {
            TokenStore::revoke($token);
        }

        return ApiResponse::ok(['logged_out' => true]);
    }
}
