<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner;

use App\Http\Controllers\Api\Owner\Concerns\ResolvesOwnerStore;
use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class OwnerReviewController extends Controller
{
    use ResolvesOwnerStore;

    public function index(Request $request): JsonResponse
    {
        $storeNo = $this->ownerStoreNo($request);

        if ($storeNo === null) {
            return ApiResponse::error('Owner account is not linked to a store.', 'no_store', 422);
        }

        return ApiResponse::ok([], [
            'store_no' => $storeNo,
            'note' => 'Reviews table is not in the bundled dataset. Wire reviews/review_replies in Supabase.',
        ]);
    }

    public function reply(Request $request, string $review): JsonResponse
    {
        return ApiResponse::notImplemented('Review reply');
    }
}
