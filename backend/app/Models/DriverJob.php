<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class DriverJob extends Model
{
    protected $table = 'driver_jobs';

    protected $primaryKey = 'id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'code',
        'order_id',
        'store_no',
        'store_name',
        'pickup_address',
        'customer_id',
        'customer_name',
        'dropoff_address',
        'distance_km',
        'eta_minutes',
        'payout',
        'status',
        'driver_id',
        'driver_name',
    ];

    protected $casts = [
        'distance_km' => 'float',
        'eta_minutes' => 'integer',
        'payout' => 'float',
        'created_at' => 'datetime',
        'updated_at' => 'datetime',
    ];

    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class, 'order_id');
    }

    public function driver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'driver_id');
    }
}
