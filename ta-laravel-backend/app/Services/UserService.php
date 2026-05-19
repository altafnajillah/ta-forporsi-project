<?php

namespace App\Services;

use App\Models\User;

class UserService
{
    public function getAll()
    {
        return User::with(['school', 'sppg'])->paginate(10);
    }

    public function create(array $data)
    {
        return \Illuminate\Support\Facades\DB::transaction(function () use ($data) {
            $data['password'] = bcrypt($data['password']);
            
            $schoolData = $data['school'] ?? null;
            $sppgData = $data['sppg'] ?? null;
            unset($data['school'], $data['sppg']);

            $user = User::create($data);

            if ($user->role === 'admin_sekolah' && $schoolData) {
                $school = \App\Models\School::create($schoolData);
                $user->update(['school_id' => $school->id]);
            } elseif ($user->role === 'admin_sppg' && $sppgData) {
                $sppg = \App\Models\Sppg::create($sppgData);
                $user->update(['sppg_id' => $sppg->id]);
            }

            return $user;
        });
    }

    public function update(User $user, array $data)
    {
        return \Illuminate\Support\Facades\DB::transaction(function () use ($user, $data) {
            if (isset($data['password'])) {
                $data['password'] = bcrypt($data['password']);
            }

            $schoolData = $data['school'] ?? null;
            $sppgData = $data['sppg'] ?? null;
            unset($data['school'], $data['sppg']);

            $user->update($data);

            if ($user->role === 'admin_sekolah' && $schoolData && $user->school_id) {
                $school = \App\Models\School::find($user->school_id);
                if ($school) {
                    $school->update($schoolData);
                }
            } elseif ($user->role === 'admin_sppg' && $sppgData && $user->sppg_id) {
                $sppg = \App\Models\Sppg::find($user->sppg_id);
                if ($sppg) {
                    $sppg->update($sppgData);
                }
            }

            return $user;
        });
    }

    public function delete(User $user)
    {
        return $user->delete();
    }
}
