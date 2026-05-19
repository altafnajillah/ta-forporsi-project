<?php

namespace App\Services;

use App\Models\PortionRequest;

class PortionRequestService
{
    public function getAll()
    {
        return PortionRequest::with('school')->orderBy('tanggal', 'desc')->get();
    }

    public function create(array $data)
    {
        return PortionRequest::create($data);
    }

    public function update(PortionRequest $request, array $data)
    {
        $request->update($data);
        return $request;
    }

    public function delete(PortionRequest $request)
    {
        return $request->delete();
    }

    public function getBySchool($user)
    {
        return PortionRequest::where('school_id', $user->school_id)->orderBy('tanggal', 'desc')->get();
    }

    public function getBySppg($user)
    {
        return PortionRequest::select('portion_requests.*')
            ->join('schools', 'portion_requests.school_id', '=', 'schools.id')
            ->where('schools.sppg_id', $user->sppg_id)
            ->with('school')
            ->orderBy('tanggal', 'desc')->get();
    }
}
