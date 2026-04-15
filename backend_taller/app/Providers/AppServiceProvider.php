<?php

namespace App\Providers;

use App\Domain\Assistance\Repositories\AssistanceRequestRepositoryInterface;
use App\Domain\Provider\Repositories\ProviderRepositoryInterface;
use App\Infrastructure\Persistence\Repositories\EloquentAssistanceRequestRepository;
use App\Infrastructure\Persistence\Repositories\EloquentProviderRepository;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\ServiceProvider;
use Throwable;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->bind(
            AssistanceRequestRepositoryInterface::class,
            EloquentAssistanceRequestRepository::class
        );

        $this->app->bind(
            ProviderRepositoryInterface::class,
            EloquentProviderRepository::class
        );
    }

    public function boot(): void
    {
        if (config('database.default') !== 'sqlite') {
            return;
        }

        $databasePath = config('database.connections.sqlite.database');

        if (!$databasePath) {
            return;
        }

        if (!str_starts_with($databasePath, DIRECTORY_SEPARATOR)) {
            $databasePath = base_path($databasePath);
        }

        if (!file_exists($databasePath)) {
            return;
        }

        try {
            DB::statement('PRAGMA journal_mode=WAL;');
            DB::statement('PRAGMA synchronous=NORMAL;');
        } catch (Throwable $e) {
            //
        }
    }
}