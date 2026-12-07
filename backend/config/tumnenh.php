<?php

/*
|--------------------------------------------------------------------------
| TumNenh domain configuration
|--------------------------------------------------------------------------
|
| The only switch that matters while the dataset is local: DATA_SOURCE.
| `json` reads database/data/stores.json + storage/app/local/*.json.
| `supabase` swaps the repository bindings in RepositoryServiceProvider.
|
*/

return [

    'data_source' => env('DATA_SOURCE', 'json'),

    'dataset_path' => env('TUMNEH_DATASET_PATH', database_path('data')),

    'local_path' => env('TUMNEH_LOCAL_PATH', storage_path('app/local')),

    'delivery_fee' => (float) env('TUMNEH_DELIVERY_FEE', 0.75),

    'currency' => env('TUMNEH_CURRENCY', 'USD'),

    'otp_demo_code' => env('TUMNEH_OTP_DEMO_CODE', '123456'),

    'token_ttl_hours' => (int) env('TUMNEH_TOKEN_TTL_HOURS', 720),

];
