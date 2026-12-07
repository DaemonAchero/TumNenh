<?php

declare(strict_types=1);

namespace App\Providers;

use App\Repositories\Contracts\DriverRepositoryInterface;
use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Repositories\Contracts\UserRepositoryInterface;
use App\Repositories\Json\JsonDriverRepository;
use App\Repositories\Json\JsonOrderRepository;
use App\Repositories\Json\JsonStoreRepository;
use App\Repositories\Json\JsonUserRepository;
use App\Repositories\Supabase\SupabaseDriverRepository;
use App\Repositories\Supabase\SupabaseOrderRepository;
use App\Repositories\Supabase\SupabaseStoreRepository;
use App\Repositories\Supabase\SupabaseUserRepository;
use Illuminate\Support\ServiceProvider;
use InvalidArgumentException;

/**
 * The single swap point between the local JSON dataset and Supabase Postgres.
 *
 * Controllers only ever see the contracts. Flip DATA_SOURCE=supabase and the
 * Supabase implementations take over once they are filled in.
 */
class RepositoryServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $source = (string) config('tumnenh.data_source', 'json');

        $bindings = match ($source) {
            'json' => [
                StoreRepositoryInterface::class => JsonStoreRepository::class,
                OrderRepositoryInterface::class => JsonOrderRepository::class,
                DriverRepositoryInterface::class => JsonDriverRepository::class,
                UserRepositoryInterface::class => JsonUserRepository::class,
            ],
            'supabase' => [
                StoreRepositoryInterface::class => SupabaseStoreRepository::class,
                OrderRepositoryInterface::class => SupabaseOrderRepository::class,
                DriverRepositoryInterface::class => SupabaseDriverRepository::class,
                UserRepositoryInterface::class => SupabaseUserRepository::class,
            ],
            default => throw new InvalidArgumentException(
                "Unknown DATA_SOURCE [{$source}]. Use json or supabase."
            ),
        };

        foreach ($bindings as $contract => $concrete) {
            $this->app->bind($contract, $concrete);
        }
    }
}
