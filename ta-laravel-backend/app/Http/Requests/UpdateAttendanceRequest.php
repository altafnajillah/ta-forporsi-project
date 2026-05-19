<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateAttendanceRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Get the validation rules that apply to the request.
     *
     * @return array<string, ValidationRule|array<mixed>|string>
     */
    public function rules(): array
    {
        return [
            'school_id' => 'sometimes|required|exists:schools,id',
            'tanggal' => 'sometimes|required|date',
            'jumlah_hadir' => 'sometimes|required|integer|min:0',
            'keterangan' => 'nullable|string',
        ];
    }
}
