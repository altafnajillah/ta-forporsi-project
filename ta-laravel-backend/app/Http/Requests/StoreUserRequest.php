<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreUserRequest extends FormRequest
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
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|unique:users,email',
            'password' => 'required|string|min:6',
            'role' => 'required|in:admin_pemerintah,admin_sekolah,admin_sppg',
            'school' => 'required_if:role,admin_sekolah|array',
            'school.nama_sekolah' => 'required_if:role,admin_sekolah|string|max:255',
            'school.alamat' => 'required_if:role,admin_sekolah|string',
            'school.jumlah_siswa_total' => 'required_if:role,admin_sekolah|integer|min:0',
            'school.sppg_id' => 'required_if:role,admin_sekolah|exists:sppgs,id',
            'sppg' => 'required_if:role,admin_sppg|array',
            'sppg.nama_sppg' => 'required_if:role,admin_sppg|string|max:255',
            'sppg.alamat' => 'required_if:role,admin_sppg|string',
            'sppg.no_telp' => 'required_if:role,admin_sppg|string',
        ];
    }
}
