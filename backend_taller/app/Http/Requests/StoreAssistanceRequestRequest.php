<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreAssistanceRequestRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'client_name' => 'required|string|max:255',
            'vehicle_plate' => 'required|string|max:20',
            'location' => 'required|string|max:255',
            'description' => 'required|string',
            'provider_id' => 'required|exists:providers,id',
        ];
    }
}