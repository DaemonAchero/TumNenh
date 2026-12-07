<?php

declare(strict_types=1);

namespace App\Support;

use Illuminate\Http\JsonResponse;

final class ApiResponse
{
    /**
     * Khmer store and dish names are UTF-8. Without an explicit charset some
     * clients (and every Windows console) decode the body as ANSI and render
     * the Khmer text as question marks.
     */
    private const JSON_HEADERS = ['Content-Type' => 'application/json; charset=utf-8'];

    public static function ok(mixed $data = null, array $meta = [], int $status = 200): JsonResponse
    {
        $body = ['ok' => true, 'data' => $data];

        if ($meta !== []) {
            $body['meta'] = $meta;
        }

        return response()->json($body, $status, self::JSON_HEADERS);
    }

    public static function error(
        string $message,
        string $code = 'error',
        int $status = 400,
        array $details = [],
    ): JsonResponse {
        return response()->json([
            'ok' => false,
            'error' => [
                'code' => $code,
                'message' => $message,
                'details' => $details,
            ],
        ], $status, self::JSON_HEADERS);
    }

    public static function notImplemented(string $feature): JsonResponse
    {
        return self::error(
            "{$feature} is a skeleton endpoint. Implement it in the matching repository / service.",
            'not_implemented',
            501,
        );
    }
}
