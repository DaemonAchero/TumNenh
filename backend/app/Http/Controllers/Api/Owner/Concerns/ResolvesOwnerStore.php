<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Owner\Concerns;

use Illuminate\Http\Request;

trait ResolvesOwnerStore
{
    private function ownerStoreNo(Request $request): ?string
    {
        $user = $request->user();

        return $user?->storeNo;
    }
}
