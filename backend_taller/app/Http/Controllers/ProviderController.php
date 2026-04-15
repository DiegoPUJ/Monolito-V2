<?php

namespace App\Http\Controllers;

use App\Application\Provider\Services\ListProvidersService;

class ProviderController extends Controller
{
    public function __construct(
        private readonly ListProvidersService $listProvidersService
    ) {}

    public function index()
    {
        return response()->json(
            $this->listProvidersService->execute()
        );
    }
}