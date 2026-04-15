<?php

namespace App\Application\Assistance\Services;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use Illuminate\Support\Collection;

class ListAssistanceRequestsService
{
    public function __construct(
        private readonly AssistanceRequestRepositoryInterface $assistanceRequestRepository
    ) {}

    public function execute(?string $status = null): Collection
    {
        return $this->assistanceRequestRepository->findAll($status);
    }
}