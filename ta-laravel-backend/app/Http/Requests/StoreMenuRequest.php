<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Foundation\Http\FormRequest;

class StoreMenuRequest extends FormRequest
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
            // 'sppg_id' => 'required|exists:sppgs,id',
            'nama_menu' => 'required|string|max:255',
            'deskripsi' => 'nullable|string',
            'tanggal_saji' => 'required|date',
            'gizi' => 'required|string',
            'harga' => 'required|numeric',
        ];
    }
}
