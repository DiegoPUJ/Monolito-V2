<?php

namespace App\Application\Provider\Services;

use App\Domain\Provider\Repositories\ProviderRepositoryInterface;
use Illuminate\Support\Collection;

class ListProvidersService
{
    public function __construct(
        private readonly ProviderRepositoryInterface $providerRepository
    ) {}

    public function execute(): Collection
    {
        return $this->providerRepository->findAll();
    }
}