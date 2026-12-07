<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner;

use App\Http\Controllers\Api\Owner\Concerns\ResolvesOwnerStore;
use App\Http\Controllers\Controller;
use App\Repositories\Contracts\OrderRepositoryInterface;
use App\Support\ApiResponse;
use App\Support\OrderStatus;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class OwnerAnalyticsController extends Controller
{
    use ResolvesOwnerStore;

    public function __construct(private readonly OrderRepositoryInterface $orders) {}

    public function summary(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        $orders = $this->orders->all($storeNo);
        $billable = array_filter(
            $orders,
            static fn (array $order): bool => (string) $order['status'] !== OrderStatus::CANCELLED,
        );

        $revenue = (float) array_sum(array_map(
            static fn (array $order): float => (float) $order['total'],
            $billable,
        ));

        $recent = array_slice($orders, 0, 7);

        return ApiResponse::ok([
            'store_no' => $storeNo,
            'orders' => count($orders),
            'active_orders' => count(array_filter(
                $orders,
                static fn (array $order): bool => OrderStatus::isActive((string) $order['status']),
            )),
            'completed_orders' => count(array_filter(
                $orders,
                static fn (array $order): bool => (string) $order['status'] === OrderStatus::DELIVERED,
            )),
            'revenue' => round($revenue, 2),
            'average_order_value' => count($billable) > 0
                ? round($revenue / count($billable), 2)
                : 0.0,
            'recent_orders' => $recent,
        ]);
    }
}
