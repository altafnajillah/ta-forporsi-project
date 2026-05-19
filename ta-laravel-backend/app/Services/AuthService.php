<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthService
{
    public function login(array $data)
    {
        $user = User::where('email', $data['email'])->first();

        if (!$user || !Hash::check($data['password'], $user->password)) {
            // throw ValidationException::withMessages([
            //     'email' => ['Kredensial yang diberikan salah.'],
            // ]);
            return [
                'success' => false,
                'message' => 'Kredensial yang diberikan salah.',
                'data' => null
            ];
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return [
            'success' => true,
            'message' => 'Login berhasil',
            'data' => [
                'user' => $user,
                'token' => $token,
            ]
        ];
    }

    public function logout(User $user)
    {
        return $user->currentAccessToken()->delete();
    }
}
