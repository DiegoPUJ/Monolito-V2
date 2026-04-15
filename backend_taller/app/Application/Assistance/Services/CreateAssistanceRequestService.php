<?php

namespace App\Application\Assistance\Services;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use App\Jobs\ProcessAssistanceRequest;
use App\Models\AssistanceRequest;

class CreateAssistanceRequestService
{
    public function __construct(
        private readonly AssistanceRequestRepositoryInterface $assistanceRequestRepository
    ) {}

    public function execute(array $data): AssistanceRequest
    {
        $assistanceRequest = $this->assistanceRequestRepository->create([
            'client_name' => $data['client_name'],
            'vehicle_plate' => $data['vehicle_plate'],
            'location' => $data['location'],
            'description' => $data['description'],
            'provider_id' => $data['provider_id'],
            'status' => 'pending',
            'assigned_technician' => null,
        ]);

        ProcessAssistanceRequest::dispatch($assistanceRequest->id);

        return $assistanceRequest;
    }
}