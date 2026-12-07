<?php

declare(strict_types=1);

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\Customer\CustomerAddressController;
use App\Http\Controllers\Api\Customer\CustomerOrderController;
use App\Http\Controllers\Api\Customer\CustomerProfileController;
use App\Http\Controllers\Api\Driver\DriverDocumentController;
use App\Http\Controllers\Api\Driver\DriverEarningsController;
use App\Http\Controllers\Api\Driver\DriverJobController;
use App\Http\Controllers\Api\Driver\DriverProfileController;
use App\Http\Controllers\Api\Owner\OwnerAnalyticsController;
use App\Http\Controllers\Api\Owner\OwnerMenuController;
use App\Http\Controllers\Api\Owner\OwnerOrderController;
use App\Http\Controllers\Api\Owner\OwnerPromotionController;
use App\Http\Controllers\Api\Owner\OwnerReviewController;
use App\Http\Controllers\Api\Owner\OwnerStoreController;
use App\Http\Controllers\Api\PublicCatalogController;
use Illuminate\Support\Facades\Route;

Route::get('/', static fn () => response()->json([
    'ok' => true,
    'data' => [
        'service' => 'TumNenh API',
        'version' => 'v1',
        'data_source' => config('tumnenh.data_source'),
        'roles' => ['customer', 'owner', 'driver'],
        'admin' => 'web dashboard — not part of this API',
    ],
]));

Route::prefix('v1')->group(function (): void {

    /*
    |--------------------------------------------------------------------------
    | Public
    |--------------------------------------------------------------------------
    */

    Route::post('auth/register', [AuthController::class, 'register']);
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/otp/verify', [AuthController::class, 'verifyOtp']);
    Route::post('auth/forgot-password', [AuthController::class, 'forgotPassword']);

    Route::get('catalog/stores', [PublicCatalogController::class, 'stores']);
    Route::get('catalog/stores/{storeNo}', [PublicCatalogController::class, 'store']);
    Route::get('catalog/stores/{storeNo}/menu', [PublicCatalogController::class, 'menu']);

    /*
    |--------------------------------------------------------------------------
    | Any authenticated role
    |--------------------------------------------------------------------------
    */

    Route::middleware('token.auth')->group(function (): void {
        Route::get('auth/me', [AuthController::class, 'me']);
        Route::post('auth/logout', [AuthController::class, 'logout']);
    });

    /*
    |--------------------------------------------------------------------------
    | Customer (buyer)
    |--------------------------------------------------------------------------
    */

    Route::middleware(['token.auth', 'role:customer'])->prefix('customer')->group(function (): void {
        Route::get('profile', [CustomerProfileController::class, 'show']);
        Route::patch('profile', [CustomerProfileController::class, 'update']);

        Route::get('orders', [CustomerOrderController::class, 'index']);
        Route::post('orders', [CustomerOrderController::class, 'store']);
        Route::get('orders/{order}', [CustomerOrderController::class, 'show']);
        Route::post('orders/{order}/cancel', [CustomerOrderController::class, 'cancel']);
        Route::post('cart/quote', [CustomerOrderController::class, 'quote']);

        Route::get('addresses', [CustomerAddressController::class, 'index']);
        Route::post('addresses', [CustomerAddressController::class, 'store']);
        Route::patch('addresses/{address}', [CustomerAddressController::class, 'update']);
        Route::delete('addresses/{address}', [CustomerAddressController::class, 'destroy']);
    });

    /*
    |--------------------------------------------------------------------------
    | Restaurant owner (merchant)
    |--------------------------------------------------------------------------
    */

    Route::middleware(['token.auth', 'role:owner'])->prefix('owner')->group(function (): void {
        Route::get('store', [OwnerStoreController::class, 'show']);
        Route::patch('store', [OwnerStoreController::class, 'update']);
        Route::patch('store/status', [OwnerStoreController::class, 'setStatus']);

        Route::get('menu', [OwnerMenuController::class, 'index']);
        Route::post('menu', [OwnerMenuController::class, 'store']);
        Route::patch('menu/{product}', [OwnerMenuController::class, 'update']);
        Route::delete('menu/{product}', [OwnerMenuController::class, 'destroy']);
        Route::patch('menu/{product}/availability', [OwnerMenuController::class, 'setAvailability']);

        Route::get('orders', [OwnerOrderController::class, 'index']);
        Route::get('orders/{order}', [OwnerOrderController::class, 'show']);
        Route::patch('orders/{order}/status', [OwnerOrderController::class, 'updateStatus']);

        Route::get('promotions', [OwnerPromotionController::class, 'index']);
        Route::post('promotions', [OwnerPromotionController::class, 'store']);

        Route::get('reviews', [OwnerReviewController::class, 'index']);
        Route::post('reviews/{review}/reply', [OwnerReviewController::class, 'reply']);

        Route::get('analytics/summary', [OwnerAnalyticsController::class, 'summary']);
    });

    /*
    |--------------------------------------------------------------------------
    | Deliverer
    |--------------------------------------------------------------------------
    */

    Route::middleware(['token.auth', 'role:driver'])->prefix('driver')->group(function (): void {
        Route::get('profile', [DriverProfileController::class, 'show']);
        Route::patch('status', [DriverProfileController::class, 'setStatus']);

        Route::get('jobs', [DriverJobController::class, 'index']);
        Route::get('jobs/{job}', [DriverJobController::class, 'show']);
        Route::post('jobs/{job}/accept', [DriverJobController::class, 'accept']);
        Route::post('jobs/{job}/advance', [DriverJobController::class, 'advance']);

        Route::get('earnings', [DriverEarningsController::class, 'index']);
        Route::get('documents', [DriverDocumentController::class, 'index']);
        Route::post('documents', [DriverDocumentController::class, 'store']);
    });
});
