<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Driver;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class DriverEarningsController extends Controller
{
    public function __construct(private readonly DriverRepositoryInterface $drivers) {}

    public function index(Request $request): JsonResponse
    {
        return ApiResponse::ok($this->drivers->earnings($request->user()->id));
    }
}
