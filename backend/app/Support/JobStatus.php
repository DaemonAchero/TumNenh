<?php

declare(strict_types=1);

namespace App\Support;

final class JobStatus
{
    public const AVAILABLE = 'available';

    public const ASSIGNED = 'assigned';

    public const PICKED_UP = 'picked_up';

    public const DELIVERING = 'delivering';

    public const DELIVERED = 'delivered';

    public const ALL = [
        self::AVAILABLE,
        self::ASSIGNED,
        self::PICKED_UP,
        self::DELIVERING,
        self::DELIVERED,
    ];

    private const NEXT = [
        self::ASSIGNED => self::PICKED_UP,
        self::PICKED_UP => self::DELIVERING,
        self::DELIVERING => self::DELIVERED,
    ];

    public static function next(string $status): ?string
    {
        return self::NEXT[$status] ?? null;
    }
}
