<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\Driver;

use App\Http\Controllers\Controller;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class DriverDocumentController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        return ApiResponse::ok([
            ['type' => 'national_id', 'label' => 'National ID', 'status' => 'approved'],
            ['type' => 'driving_licence', 'label' => 'Driving licence', 'status' => 'approved'],
            ['type' => 'vehicle_registration', 'label' => 'Vehicle registration', 'status' => 'approved'],
        ], [
            'note' => 'Document uploads land in the Supabase Storage bucket driver-documents.',
        ]);
    }

    public function store(Request $request): JsonResponse
    {
        return ApiResponse::notImplemented('Document upload');
    }
}
