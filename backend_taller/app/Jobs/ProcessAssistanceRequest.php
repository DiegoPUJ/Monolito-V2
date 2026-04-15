<?php

namespace App\Jobs;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Queue\Queueable;

class ProcessAssistanceRequest implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public int $assistanceRequestId
    ) {}

    public function handle(
        AssistanceRequestRepositoryInterface $assistanceRequestRepository
    ): void {
        $assistanceRequestRepository->updateStatus(
            $this->assistanceRequestId,
            'processing'
        );

        sleep(30);

        $assistanceRequestRepository->markAsCompleted(
            $this->assistanceRequestId
        );
    }
}