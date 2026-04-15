<?php

namespace App\Application\Assistance\Services;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use App\Models\AssistanceRequest;

class AssignTechnicianService
{
    public function __construct(
        private readonly AssistanceRequestRepositoryInterface $assistanceRequestRepository
    ) {}

    public function execute(int $requestId, string $technicianName): AssistanceRequest
    {
        return $this->assistanceRequestRepository->assignTechnician(
            $requestId,
            $technicianName
        );
    }
}