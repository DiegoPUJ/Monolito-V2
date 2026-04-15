<?php

namespace App\Http\Controllers;

use App\Application\Assistance\Services\AssignTechnicianService;
use App\Application\Assistance\Services\CreateAssistanceRequestService;
use App\Application\Assistance\Services\ListAssistanceRequestsService;
use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use App\Http\Requests\AssignTechnicianRequest;
use App\Http\Requests\StoreAssistanceRequestRequest;
use Illuminate\Http\Request;

class AssistanceRequestController extends Controller
{
    public function __construct(
        private readonly CreateAssistanceRequestService $createAssistanceRequestService,
        private readonly AssignTechnicianService $assignTechnicianService,
        private readonly ListAssistanceRequestsService $listAssistanceRequestsService,
        private readonly AssistanceRequestRepositoryInterface $assistanceRequestRepository,
    ) {}

    public function index(Request $request)
    {
        $requests = $this->listAssistanceRequestsService->execute($request->status);

        return response()->json($requests);
    }

    public function store(StoreAssistanceRequestRequest $request)
    {
        $assistanceRequest = $this->createAssistanceRequestService->execute(
            $request->validated()
        );

        return response()->json([
            'message' => 'Solicitud recibida y en proceso',
            'id' => $assistanceRequest->id,
            'status' => $assistanceRequest->status,
        ], 202);
    }

    public function show(string $id)
    {
        $assistanceRequest = $this->assistanceRequestRepository->findById((int) $id);

        return response()->json($assistanceRequest);
    }

    public function assignTechnician(AssignTechnicianRequest $request, string $id)
    {
        $assistanceRequest = $this->assignTechnicianService->execute(
            (int) $id,
            $request->validated()['assigned_technician']
        );

        return response()->json([
            'message' => 'Técnico asignado correctamente',
            'request' => $assistanceRequest,
        ]);
    }
}