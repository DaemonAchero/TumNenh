<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Driver;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class DriverProfileController extends Controller
{
    public function __construct(private readonly DriverRepositoryInterface $drivers) {}

    public function show(Request $request): JsonResponse
    {
        $user = $request->user();

        return ApiResponse::ok([
            ...$user->toArray(),
            'is_online' => $this->drivers->isOnline($user->id),
        ]);
    }

    public function setStatus(Request $request): JsonResponse
    {
        $data = $request->validate([
            'online' => ['required', 'boolean'],
        ]);

        $user = $request->user();
        $online = $this->drivers->setOnline($user->id, (bool) $data['online']);

        return ApiResponse::ok([
            'driver_id' => $user->id,
            'is_online' => $online,
        ]);
    }
}
