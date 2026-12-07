<?php

declare(strict_types=1);

namespace App\Repositories\Json;

use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Support\LocalStore;
use App\Support\OrderStatus;

final class JsonOrderRepository implements OrderRepositoryInterface
{
    public function all(?string $storeNo = null, ?string $customerId = null): array
    {
        $orders = array_filter($this->rows(), function (array $order) use ($storeNo, $customerId): bool {
            if ($storeNo !== null && (string) ($order['store_no'] ?? '') !== $storeNo) {
                return false;
            }

            if ($customerId !== null && (string) ($order['customer_id'] ?? '') !== $customerId) {
                return false;
            }

            return true;
        });

        usort(
            $orders,
            static fn (array $a, array $b): int => strcmp(
                (string) ($b['created_at'] ?? ''),
                (string) ($a['created_at'] ?? ''),
            ),
        );

        return array_map(fn (array $order): array => $this->present($order), array_values($orders));
    }

    public function find(string $id): ?array
    {
        foreach ($this->rows() as $row) {
            if ((string) ($row['id'] ?? '') === $id) {
                return $this->present($row);
            }
        }

        return null;
    }

    public function create(array $payload): array
    {
        $now = now()->toIso8601String();

        $row = [
            'id' => 'ord_'.bin2hex(random_bytes(6)),
            'code' => 'TN-'.strtoupper(substr(bin2hex(random_bytes(3)), 0, 6)),
            'store_no' => (string) $payload['store_no'],
            'store_name' => (string) $payload['store_name'],
            'customer_id' => (string) $payload['customer_id'],
            'customer_name' => (string) $payload['customer_name'],
            'customer_phone' => $payload['customer_phone'] ?? null,
            'address' => (string) $payload['address'],
            'items' => array_values((array) $payload['items']),
            'subtotal' => round((float) $payload['subtotal'], 2),
            'delivery_fee' => round((float) $payload['delivery_fee'], 2),
            'total' => round((float) $payload['total'], 2),
            'status' => OrderStatus::PENDING,
            'note' => $payload['note'] ?? null,
            'payment_method' => (string) ($payload['payment_method'] ?? 'Cash'),
            'driver_id' => null,
            'driver_name' => null,
            'created_at' => $now,
            'updated_at' => $now,
        ];

        LocalStore::mutate('orders', static fn (array $rows): array => [...$rows, $row], $this->seed());

        return $this->present($row);
    }

    public function updateStatus(string $id, string $status, ?string $driverName = null): ?array
    {
        if (! in_array($status, OrderStatus::ALL, true)) {
            return null;
        }

        $updated = null;

        LocalStore::mutate('orders', function (array $rows) use ($id, $status, $driverName, &$updated): array {
            foreach ($rows as $index => $row) {
                if ((string) ($row['id'] ?? '') !== $id) {
                    continue;
                }

                $rows[$index]['status'] = $status;
                $rows[$index]['updated_at'] = now()->toIso8601String();

                if ($driverName !== null) {
                    $rows[$index]['driver_name'] = $driverName;
                }

                $updated = $this->present($rows[$index]);
            }

            return $rows;
        }, $this->seed());

        return $updated;
    }

    public function cancel(string $id): ?array
    {
        return $this->updateStatus($id, OrderStatus::CANCELLED);
    }

    /**
     * @return array<int, array>
     */
    private function rows(): array
    {
        $local = LocalStore::read('orders');

        return $local !== [] ? $local : $this->seed();
    }

    /**
     * @return array<int, array>
     */
    private function seed(): array
    {
        $path = rtrim((string) config('tumnenh.dataset_path'), '/\\')
            .DIRECTORY_SEPARATOR.'orders.json';

        if (! is_file($path)) {
            return [];
        }

        $decoded = json_decode((string) file_get_contents($path), true);

        return is_array($decoded) ? ($decoded['orders'] ?? []) : [];
    }

    private function present(array $row): array
    {
        $items = array_map(static fn (array $item): array => [
            'product_id' => (string) ($item['product_id'] ?? ''),
            'name' => (string) ($item['name'] ?? ''),
            'quantity' => (int) ($item['quantity'] ?? 0),
            'unit_price' => round((float) ($item['unit_price'] ?? 0), 2),
            'total' => round((float) ($item['total'] ?? 0), 2),
        ], (array) ($row['items'] ?? []));

        return [
            ...$row,
            'items' => $items,
            'item_count' => (int) array_sum(array_column($items, 'quantity')),
        ];
    }
}
