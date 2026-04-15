<?php

namespace App\Infrastructure\Persistence\Repositories;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use App\Models\AssistanceRequest;
use Illuminate\Support\Collection;
use Carbon\Carbon;

class EloquentAssistanceRequestRepository implements AssistanceRequestRepositoryInterface
{
    public function create(array $data): AssistanceRequest
    {
        return AssistanceRequest::create($data);
    }

    public function findById(int $id): AssistanceRequest
    {
        return AssistanceRequest::with('provider')->findOrFail($id);
    }

    public function findAll(?string $status = null): Collection
    {
        $query = AssistanceRequest::with('provider')->orderByDesc('id');

        if ($status !== null && $status !== '') {
            $query->where('status', $status);
        }

        return $query->get();
    }

    public function assignTechnician(int $id, string $technicianName): AssistanceRequest
    {
        $assistanceRequest = AssistanceRequest::findOrFail($id);

        $assistanceRequest->update([
            'assigned_technician' => $technicianName,
        ]);

        return $assistanceRequest->load('provider');
    }

    public function updateStatus(int $id, string $status): AssistanceRequest
    {
        $assistanceRequest = AssistanceRequest::findOrFail($id);

        $assistanceRequest->update([
            'status' => $status,
        ]);

        return $assistanceRequest->fresh(['provider']);
    }

    public function markAsCompleted(int $id): AssistanceRequest
    {
        $assistanceRequest = AssistanceRequest::findOrFail($id);

        $assistanceRequest->update([
            'status' => 'completed',
            'processed_at' => Carbon::now(),
        ]);

        return $assistanceRequest->fresh(['provider']);
    }
}