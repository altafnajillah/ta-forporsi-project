<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class UpdateUserRequest extends FormRequest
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
        $userId = $this->route('user') ? $this->route('user')->id : null;
        return [
            'name' => 'sometimes|required|string|max:255',
            'email' => 'sometimes|required|email|unique:users,email,' . $userId,
            'password' => 'nullable|string|min:6',
            'role' => 'sometimes|required|in:admin_pemerintah,admin_sekolah,admin_sppg',
            'school' => 'nullable|array',
            'school.nama_sekolah' => 'sometimes|required_with:school|string|max:255',
            'school.alamat' => 'sometimes|required_with:school|string',
            'school.jumlah_siswa_total' => 'sometimes|required_with:school|integer|min:0',
            'school.sppg_id' => 'sometimes|required_with:school|exists:sppgs,id',
            'sppg' => 'nullable|array',
            'sppg.nama_sppg' => 'sometimes|required_with:sppg|string|max:255',
            'sppg.alamat' => 'sometimes|required_with:sppg|string',
            'sppg.no_telp' => 'sometimes|required_with:sppg|string',
        ];
    }
}
