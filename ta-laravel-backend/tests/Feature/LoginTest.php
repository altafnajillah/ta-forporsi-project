<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;
use App\Models\User;

class LoginTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_can_login_with_valid_credentials()
    {
        $user = User::factory()->create([
            'email' => 'testcase@mail.com',
            'password' => bcrypt('password'),
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'testcase@mail.com',
            'password' => 'password',
        ]);

        $response->assertJsonStructure([
            'success',
            'message',
            'data' => [
                'token',
                'user' => [
                    'id',
                    'name',
                    'email',
                ],
            ],
        ]);

        $response->assertJsonFragment([
            'success' => true,
            'message' => 'Login berhasil',
        ]);
    }

    public function test_it_cant_login_with_invalid_credentials()
    {
        $response = $this->postJson('/api/login', [
            'email' => 'testcase@mail.com',
            'password' => 'wrong_password',
        ]);

        $response->assertJsonFragment([
            'success' => false,
            'message' => 'Kredensial yang diberikan salah.',
        ]);
    }

    public function test_it_cant_login_with_unregistered_email()
    {
        $response = $this->postJson('/api/login', [
            'email' => 'unregistered@mail.com',
            'password' => 'password',
        ]);

        $response->assertJsonFragment([
            'success' => false,
            'message' => 'Kredensial yang diberikan salah.',
        ]);
    }

    public function test_it_cant_login_without_password()
    {
        $response = $this->postJson('/api/login', [
            'email' => 'unregistered@mail.com',
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['password']);
    }

    public function test_it_cant_login_without_email()
    {
        $response = $this->postJson('/api/login', [
            'password' => 'password',
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['email']);
    }

    public function test_it_cant_login_with_invalid_email_format()
    {
        $response = $this->postJson('/api/login', [
            'email' => 'invalid-email',
            'password' => 'password',
        ]);

        $response->assertStatus(422)
                 ->assertJsonValidationErrors(['email']);
    }

    // public function test_user_role_admin_pemerintah()
    // {
    //     $user = User::factory()->create([
    //         'email' => 'testcase@mail.com',
    //         'password' => bcrypt('password'),
    //         'role' => 'admin_pemerintah',
    //     ]);

    //     $response = $this->postJson('/api/login', [
    //         'email' => 'testcase@mail.com',
    //         'password' => 'password',
    //     ]);

    //     $response->assertJsonFragment([
    //         'role' => 'admin_pemerintah',
    //     ]);
    // }

    // public function test_user_role_admin_sekolah()
    // {
    //     $user = User::factory()->create([
    //         'email' => 'testcase@mail.com',
    //         'password' => bcrypt('password'),
    //         'role' => 'admin_sekolah',
    //     ]);

    //     $response = $this->postJson('/api/login', [
    //         'email' => 'testcase@mail.com',
    //         'password' => 'password',
    //     ]);

    //     $response->assertJsonFragment([
    //         'role' => 'admin_sekolah',
    //     ]);
    // }

    // public function test_user_role_sppg()
    // {
    //     $user = User::factory()->create([
    //         'email' => 'testcase@mail.com',
    //         'password' => bcrypt('password'),
    //         'role' => 'admin_sppg',
    //     ]);

    //     $response = $this->postJson('/api/login', [
    //         'email' => 'testcase@mail.com',
    //         'password' => 'password',
    //     ]);

    //     $response->assertJsonFragment([
    //         'role' => 'admin_sppg',
    //     ]);
    // }
}
