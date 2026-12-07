<?php

declare(strict_types=1);

namespace App\Repositories\Json;

use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Support\JobStatus;
use App\Support\LocalStore;
use Illuminate\Support\Carbon;

final class JsonDriverRepository implements DriverRepositoryInterface
{
    public function all(?string $status = null): array
    {
        $jobs = (array) ($this->state()['jobs'] ?? []);

        if ($status !== null) {
            $jobs = array_values(array_filter(
                $jobs,
                static fn (array $job): bool => (string) ($job['status'] ?? '') === $status,
            ));
        }

        usort(
            $jobs,
            static fn (array $a, array $b): int => strcmp(
                (string) ($b['created_at'] ?? ''),
                (string) ($a['created_at'] ?? ''),
            ),
        );

        return array_map(fn (array $job): array => $this->present($job), $jobs);
    }

    public function find(string $id): ?array
    {
        foreach ((array) ($this->state()['jobs'] ?? []) as $job) {
            if ((string) ($job['id'] ?? '') === $id) {
                return $this->present($job);
            }
        }

        return null;
    }

    public function accept(string $jobId, string $driverId, string $driverName): ?array
    {
        return $this->mutateJob($jobId, static function (array $job) use ($driverId, $driverName): array {
            if ((string) ($job['status'] ?? '') !== JobStatus::AVAILABLE) {
                return $job;
            }

            $job['status'] = JobStatus::ASSIGNED;
            $job['driver_id'] = $driverId;
            $job['driver_name'] = $driverName;
            $job['updated_at'] = now()->toIso8601String();

            return $job;
        });
    }

    public function advance(string $jobId): ?array
    {
        return $this->mutateJob($jobId, static function (array $job): array {
            $next = JobStatus::next((string) ($job['status'] ?? ''));

            if ($next === null) {
                return $job;
            }

            $job['status'] = $next;
            $job['updated_at'] = now()->toIso8601String();

            return $job;
        });
    }

    public function earnings(string $driverId): array
    {
        $completed = array_values(array_filter(
            (array) ($this->state()['jobs'] ?? []),
            static fn (array $job): bool => (string) ($job['driver_id'] ?? '') === $driverId
                && (string) ($job['status'] ?? '') === JobStatus::DELIVERED,
        ));

        $today = now()->toDateString();
        $weekStart = now()->subDays(6)->startOfDay();
        $todayTotal = 0.0;
        $weekTotal = 0.0;
        $total = 0.0;

        foreach ($completed as $job) {
            $payout = (float) ($job['payout'] ?? 0);
            $total += $payout;

            $at = isset($job['updated_at']) ? Carbon::parse((string) $job['updated_at']) : null;

            if ($at === null) {
                continue;
            }

            if ($at->toDateString() === $today) {
                $todayTotal += $payout;
            }

            if ($at->greaterThanOrEqualTo($weekStart)) {
                $weekTotal += $payout;
            }
        }

        return [
            'today' => round($todayTotal, 2),
            'week' => round($weekTotal, 2),
            'total' => round($total, 2),
            'completed' => count($completed),
            'jobs' => array_map(fn (array $job): array => $this->present($job), $completed),
        ];
    }

    public function isOnline(string $driverId): bool
    {
        return (bool) ($this->state()['online'][$driverId] ?? false);
    }

    public function setOnline(string $driverId, bool $online): bool
    {
        LocalStore::mutate('driver_jobs', static function (array $state) use ($driverId, $online): array {
            $state['online'] ??= [];
            $state['online'][$driverId] = $online;

            return $state;
        }, $this->seed());

        return $online;
    }

    /**
     * @param  callable(array): array  $mutator
     */
    private function mutateJob(string $jobId, callable $mutator): ?array
    {
        $updated = null;

        LocalStore::mutate('driver_jobs', function (array $state) use ($jobId, $mutator, &$updated): array {
            $state['jobs'] = (array) ($state['jobs'] ?? []);

            foreach ($state['jobs'] as $index => $job) {
                if ((string) ($job['id'] ?? '') !== $jobId) {
                    continue;
                }

                $state['jobs'][$index] = $mutator($job);
                $updated = $this->present($state['jobs'][$index]);
            }

            return $state;
        }, $this->seed());

        return $updated;
    }

    private function state(): array
    {
        $local = LocalStore::read('driver_jobs');

        return $local !== [] ? $local : $this->seed();
    }

    private function seed(): array
    {
        $path = rtrim((string) config('tumnenh.dataset_path'), '/\\')
            .DIRECTORY_SEPARATOR.'driver_jobs.json';

        if (! is_file($path)) {
            return ['online' => [], 'jobs' => []];
        }

        $decoded = json_decode((string) file_get_contents($path), true);

        return is_array($decoded) ? $decoded : ['online' => [], 'jobs' => []];
    }

    private function present(array $job): array
    {
        return [
            ...$job,
            'distance_km' => round((float) ($job['distance_km'] ?? 0), 2),
            'eta_minutes' => (int) ($job['eta_minutes'] ?? 0),
            'payout' => round((float) ($job['payout'] ?? 0), 2),
        ];
    }
}
