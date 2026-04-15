<?php

namespace App\Infrastructure\Persistence\Repositories;

use App\Domain\Provider\Repositories\ProviderRepositoryInterface;
use App\Models\Provider;
use Illuminate\Support\Collection;

class EloquentProviderRepository implements ProviderRepositoryInterface
{
    public function findAll(): Collection
    {
        return Provider::orderBy('name')->get();
    }
}