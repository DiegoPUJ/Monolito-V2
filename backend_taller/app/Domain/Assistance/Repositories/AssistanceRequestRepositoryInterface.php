<?php

namespace App\Domain\Assistance\Repositories;

use App\Models\AssistanceRequest;
use Illuminate\Support\Collection;

interface AssistanceRequestRepositoryInterface
{
    public function create(array $data): AssistanceRequest;

    public function findById(int $id): AssistanceRequest;

    public function findAll(?string $status = null): Collection;

    public function assignTechnician(int $id, string $technicianName): AssistanceRequest;

    public function updateStatus(int $id, string $status): AssistanceRequest;

    public function markAsCompleted(int $id): AssistanceRequest;
}