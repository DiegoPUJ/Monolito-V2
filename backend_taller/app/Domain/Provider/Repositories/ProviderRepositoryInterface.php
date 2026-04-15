<?php

namespace App\Domain\Provider\Repositories;

use Illuminate\Support\Collection;

interface ProviderRepositoryInterface
{
    public function findAll(): Collection;
}