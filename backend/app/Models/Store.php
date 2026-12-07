<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Store extends Model
{
    protected $table = 'stores';

    protected $primaryKey = 'store_no';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'store_no',
        'name',
        'name_km',
        'name_display',
        'logo_url',
        'photo_url',
        'distance_m',
        'review_score',
        'review_count',
        'delivery_min',
        'is_open',
    ];

    protected $casts = [
        'distance_m' => 'float',
        'review_score' => 'float',
        'review_count' => 'integer',
        'delivery_min' => 'integer',
        'is_open' => 'boolean',
    ];

    public function products(): HasMany
    {
        return $this->hasMany(Product::class, 'store_no', 'store_no');
    }

    public function orders(): HasMany
    {
        return $this->hasMany(Order::class, 'store_no', 'store_no');
    }

    public function promotions(): HasMany
    {
        return $this->hasMany(Promotion::class, 'store_no', 'store_no');
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(Review::class, 'store_no', 'store_no');
    }
}
