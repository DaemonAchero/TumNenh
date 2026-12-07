<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Customer;

use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use App\Support\LocalStore;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Address book stored in storage/app/local/addresses.json until Supabase.
 */
final class CustomerAddressController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $userId = $request->user()->id;

        $rows = array_values(array_filter(
            LocalStore::read('addresses'),
            static fn (array $address): bool => (string) ($address['user_id'] ?? '') === $userId,
        ));

        return ApiResponse::ok($rows);
    }

    public function store(Request $request): JsonResponse
    {
        $data = $request->validate([
            'label' => ['required', 'string', 'max:40'],
            'line' => ['required', 'string', 'max:255'],
            'note' => ['nullable', 'string', 'max:255'],
            'is_default' => ['nullable', 'boolean'],
        ]);

        $userId = $request->user()->id;
        $row = [
            'id' => 'addr_'.bin2hex(random_bytes(5)),
            'user_id' => $userId,
            'label' => $data['label'],
            'line' => $data['line'],
            'note' => $data['note'] ?? null,
            'is_default' => (bool) ($data['is_default'] ?? false),
        ];

        LocalStore::mutate('addresses', static function (array $rows) use ($row, $userId): array {
            if ($row['is_default']) {
                foreach ($rows as $index => $existing) {
                    if ((string) ($existing['user_id'] ?? '') === $userId) {
                        $rows[$index]['is_default'] = false;
                    }
                }
            }

            $rows[] = $row;

            return $rows;
        });

        return ApiResponse::ok($row, status: 201);
    }

    public function update(Request $request, string $address): JsonResponse
    {
        $data = $request->validate([
            'label' => ['sometimes', 'string', 'max:40'],
            'line' => ['sometimes', 'string', 'max:255'],
            'note' => ['nullable', 'string', 'max:255'],
            'is_default' => ['sometimes', 'boolean'],
        ]);

        $userId = $request->user()->id;
        $updated = null;

        LocalStore::mutate('addresses', static function (array $rows) use ($address, $userId, $data, &$updated): array {
            foreach ($rows as $index => $row) {
                if ((string) ($row['id'] ?? '') !== $address || (string) ($row['user_id'] ?? '') !== $userId) {
                    continue;
                }

                $rows[$index] = array_merge($row, $data);

                if (($data['is_default'] ?? false) === true) {
                    foreach ($rows as $other => $candidate) {
                        if ($other !== $index && (string) ($candidate['user_id'] ?? '') === $userId) {
                            $rows[$other]['is_default'] = false;
                        }
                    }
                }

                $updated = $rows[$index];
            }

            return $rows;
        });

        if ($updated === null) {
            return ApiResponse::error('Address not found.', 'not_found', 404);
        }

        return ApiResponse::ok($updated);
    }

    public function destroy(Request $request, string $address): JsonResponse
    {
        $userId = $request->user()->id;
        $found = false;

        LocalStore::mutate('addresses', static function (array $rows) use ($address, $userId, &$found): array {
            $kept = [];

            foreach ($rows as $row) {
                if ((string) ($row['id'] ?? '') === $address && (string) ($row['user_id'] ?? '') === $userId) {
                    $found = true;

                    continue;
                }

                $kept[] = $row;
            }

            return $kept;
        });

        if (! $found) {
            return ApiResponse::error('Address not found.', 'not_found', 404);
        }

        return ApiResponse::ok(['deleted' => true]);
    }
}
