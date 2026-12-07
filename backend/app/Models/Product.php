<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Product extends Model
{
    protected $table = 'products';

    protected $primaryKey = 'id';

    public $incrementing = false;

    protected $keyType = 'string';

    protected $fillable = [
        'id',
        'store_no',
        'code',
        'name',
        'name_km',
        'image_url',
        'sale_price',
        'discount_price',
        'currency',
        'is_available',
    ];

    protected $casts = [
        'sale_price' => 'float',
        'discount_price' => 'float',
        'is_available' => 'boolean',
    ];

    public function store(): BelongsTo
    {
        return $this->belongsTo(Store::class, 'store_no', 'store_no');
    }
}
