<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateSchoolRequest extends FormRequest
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
            'sppg_id' => 'sometimes|required|exists:sppgs,id',
            'nama_sekolah' => 'sometimes|required|string|max:255',
            'alamat' => 'nullable|string',
            'jumlah_siswa_total' => 'nullable|integer|min:0',
        ];
    }
}
