<?php

declare(strict_types=1);

namespace App\Repositories\Json;

use App\Repositories\Contracts\StoreRepositoryInterface;
use App\Support\Dataset;

final class JsonStoreRepository implements StoreRepositoryInterface
{
    public function paginate(array $filters = [], int $perPage = 20, int $page = 1): array
    {
        $query = mb_strtolower(trim((string) ($filters['q'] ?? '')));
        $tag = mb_strtolower(trim((string) ($filters['tag'] ?? '')));
        $sort = (string) ($filters['sort'] ?? 'distance');

        $rows = array_filter(Dataset::stores(), function (array $row) use ($query, $tag): bool {
            if ($query !== '' && ! str_contains(mb_strtolower((string) ($row['name'] ?? '')), $query)) {
                return false;
            }

            if ($tag !== '') {
                $tags = array_map(
                    static fn ($value) => mb_strtolower(trim((string) $value)),
                    (array) ($row['tags'] ?? []),
                );

                if (! in_array($tag, $tags, true)) {
                    return false;
                }
            }

            return true;
        });

        usort($rows, match ($sort) {
            'rating' => static fn (array $a, array $b): int => ((float) ($b['review_score'] ?? 0)) <=> ((float) ($a['review_score'] ?? 0)),
            'name' => static fn (array $a, array $b): int => strcmp((string) ($a['name'] ?? ''), (string) ($b['name'] ?? '')),
            default => static fn (array $a, array $b): int => ((float) ($a['distance_m'] ?? 0)) <=> ((float) ($b['distance_m'] ?? 0)),
        });

        $total = count($rows);
        $offset = max(0, ($page - 1) * $perPage);
        $slice = array_slice(array_values($rows), $offset, $perPage);

        return [
            'items' => array_map(fn (array $row): array => $this->present($row), $slice),
            'total' => $total,
        ];
    }

    public function findByNo(string $storeNo): ?array
    {
        $row = Dataset::find($storeNo);

        return $row === null ? null : $this->present($row, withProducts: true);
    }

    public function products(string $storeNo): array
    {
        $row = Dataset::find($storeNo);

        if ($row === null) {
            return [];
        }

        return array_map(
            fn (array $product): array => $this->presentProduct($product),
            (array) ($row['products'] ?? []),
        );
    }

    public function findProduct(string $storeNo, string $productId): ?array
    {
        $row = Dataset::find($storeNo);

        if ($row === null) {
            return null;
        }

        foreach ((array) ($row['products'] ?? []) as $product) {
            if ((string) ($product['id'] ?? '') === $productId) {
                return $this->presentProduct($product);
            }
        }

        return null;
    }

    private function present(array $row, bool $withProducts = false): array
    {
        $store = [
            'store_no' => (string) ($row['store_no'] ?? ''),
            'name' => trim((string) ($row['name'] ?? '')),
            'name_km' => $this->clean($row['name_km'] ?? null),
            'name_display' => $this->clean($row['name_display'] ?? null) ?? (string) ($row['name'] ?? ''),
            'logo_url' => $row['logo_url'] ?? null,
            'photo_url' => $row['photo_url'] ?? null,
            'distance_m' => (float) ($row['distance_m'] ?? 0),
            'distance_km' => round(((float) ($row['distance_m'] ?? 0)) / 1000, 2),
            'review_score' => (float) ($row['review_score'] ?? 0),
            'review_count' => (int) ($row['review_count'] ?? 0),
            'delivery_min' => (int) ($row['delivery_min'] ?? 0),
            'tags' => $this->cleanList($row['tags'] ?? []),
            'promotions' => $this->cleanList($row['promotions'] ?? []),
        ];

        if ($withProducts) {
            $store['products'] = array_map(
                fn (array $product): array => $this->presentProduct($product),
                (array) ($row['products'] ?? []),
            );
        }

        return $store;
    }

    private function presentProduct(array $row): array
    {
        $sale = (float) ($row['sale_price'] ?? 0);
        $discount = (float) ($row['discount_price'] ?? 0);

        return [
            'id' => (string) ($row['id'] ?? ''),
            'code' => (string) ($row['code'] ?? ''),
            'name' => trim((string) ($row['name'] ?? '')),
            'name_km' => $this->clean($row['name_km'] ?? null),
            'image_url' => $row['image_url'] ?? null,
            'price' => $discount > 0 ? $discount : $sale,
            'sale_price' => $sale,
            'discount_price' => $discount,
            'currency' => (string) ($row['currency'] ?? config('tumnenh.currency', 'USD')),
        ];
    }

    /**
     * @return array<int, string>
     */
    private function cleanList(mixed $values): array
    {
        return array_values(array_filter(
            array_map(fn ($value) => $this->clean($value), (array) $values),
            static fn (?string $value): bool => $value !== null,
        ));
    }

    /**
     * Defensive guard, not a fix. The shipped dataset is valid UTF-8, but if a
     * future export loses its encoding a field becomes a run of `?`, which is
     * worse to render than nothing. A single `?` is kept — it is real text.
     */
    private function clean(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        $value = trim($value);

        if ($value === '' || preg_match('/\?{2,}/', $value) === 1) {
            return null;
        }

        return $value;
    }
}
