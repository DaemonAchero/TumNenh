<?php

declare(strict_types=1);

namespace App\Repositories\Supabase\Concerns;

trait NotWired
{
    private function notWired(): never
    {
        throw new \RuntimeException(
            'Supabase repository is not implemented yet. '
            .'Set DATA_SOURCE=json for the bundled dataset, or implement this class '
            .'against the Supabase schema and keep the interface contract.'
        );
    }
}
