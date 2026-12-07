<?php

declare(strict_types=1);

namespace App\Support;

final class OrderStatus
{
    public const PENDING = 'pending';

    public const ACCEPTED = 'accepted';

    public const PREPARING = 'preparing';

    public const READY = 'ready';

    public const PICKED_UP = 'picked_up';

    public const DELIVERING = 'delivering';

    public const DELIVERED = 'delivered';

    public const CANCELLED = 'cancelled';

    public const ALL = [
        self::PENDING,
        self::ACCEPTED,
        self::PREPARING,
        self::READY,
        self::PICKED_UP,
        self::DELIVERING,
        self::DELIVERED,
        self::CANCELLED,
    ];

    private const OWNER_TRANSITIONS = [
        self::PENDING => [self::ACCEPTED, self::CANCELLED],
        self::ACCEPTED => [self::PREPARING],
        self::PREPARING => [self::READY],
    ];

    public static function isActive(string $status): bool
    {
        return in_array($status, [
            self::PENDING,
            self::ACCEPTED,
            self::PREPARING,
            self::READY,
            self::PICKED_UP,
            self::DELIVERING,
        ], true);
    }

    public static function isFinished(string $status): bool
    {
        return in_array($status, [self::DELIVERED, self::CANCELLED], true);
    }

    public static function ownerCanTransition(string $from, string $to): bool
    {
        return in_array($to, self::OWNER_TRANSITIONS[$from] ?? [], true);
    }

    public static function jobToOrder(string $jobStatus): ?string
    {
        return match ($jobStatus) {
            JobStatus::ASSIGNED => self::READY,
            JobStatus::PICKED_UP => self::PICKED_UP,
            JobStatus::DELIVERING => self::DELIVERING,
            JobStatus::DELIVERED => self::DELIVERED,
            default => null,
        };
    }
}
