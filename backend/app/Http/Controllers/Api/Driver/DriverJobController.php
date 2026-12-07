<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Driver;

use App\Http\Controllers\Controller;
use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\JobStatus;
use App\Support\OrderStatus;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class DriverJobController extends Controller
{
    public function __construct(
        private readonly DriverRepositoryInterface $drivers,
        private readonly OrderRepositoryInterface $orders,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $status = $request->query('status');

        if (is_string($status) && $status !== '') {
            $jobs = $this->drivers->all($status);

            if ($status !== JobStatus::AVAILABLE) {
                $jobs = array_values(array_filter(
                    $jobs,
                    static fn (array $job): bool => (string) ($job['driver_id'] ?? '') === $user->id,
                ));
            }

            return ApiResponse::ok($jobs, [
                'is_online' => $this->drivers->isOnline($user->id),
            ]);
        }

        $mine = array_values(array_filter(
            $this->drivers->all(),
            static fn (array $job): bool => (string) ($job['driver_id'] ?? '') === $user->id,
        ));

        $ids = array_column($mine, 'id');

        $available = array_values(array_filter(
            $this->drivers->all(JobStatus::AVAILABLE),
            static fn (array $job): bool => ! in_array((string) $job['id'], $ids, true),
        ));

        return ApiResponse::ok([...$mine, ...$available], [
            'is_online' => $this->drivers->isOnline($user->id),
        ]);
    }

    public function show(Request $request, string $job): JsonResponse
    {
        $row = $this->drivers->find($job);

        if ($row === null) {
            return ApiResponse::error('Job not found.', 'not_found', 404);
        }

        $user = $request->user();

        if ((string) $row['status'] !== JobStatus::AVAILABLE
            && (string) ($row['driver_id'] ?? '') !== $user->id) {
            return ApiResponse::error('This job belongs to another deliverer.', 'forbidden', 403);
        }

        return ApiResponse::ok($row);
    }

    public function accept(Request $request, string $job): JsonResponse
    {
        $row = $this->drivers->find($job);

        if ($row === null) {
            return ApiResponse::error('Job not found.', 'not_found', 404);
        }

        if ((string) $row['status'] !== JobStatus::AVAILABLE) {
            return ApiResponse::error('This job is no longer available.', 'job_taken', 409);
        }

        $user = $request->user();
        $updated = $this->drivers->accept($job, $user->id, $user->name);

        if ($updated === null
            || (string) $updated['status'] !== JobStatus::ASSIGNED
            || (string) ($updated['driver_id'] ?? '') !== $user->id) {
            return ApiResponse::error('This job was claimed by another deliverer.', 'job_taken', 409);
        }

        return ApiResponse::ok($updated);
    }

    public function advance(Request $request, string $job): JsonResponse
    {
        $row = $this->drivers->find($job);

        if ($row === null) {
            return ApiResponse::error('Job not found.', 'not_found', 404);
        }

        $user = $request->user();

        if ((string) ($row['driver_id'] ?? '') !== $user->id) {
            return ApiResponse::error('This job is not assigned to you.', 'forbidden', 403);
        }

        if (JobStatus::next((string) $row['status']) === null) {
            return ApiResponse::error('This job is already closed.', 'invalid_transition', 422);
        }

        $updated = $this->drivers->advance($job);

        if ($updated === null) {
            return ApiResponse::error('Could not advance this job.', 'invalid_transition', 422);
        }

        $orderStatus = OrderStatus::jobToOrder((string) $updated['status']);

        if ($orderStatus !== null && ! empty($updated['order_id'])) {
            $this->orders->updateStatus((string) $updated['order_id'], $orderStatus, $user->name);
        }

        return ApiResponse::ok($updated);
    }
}
