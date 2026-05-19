<?php

namespace App\Services;

use App\Models\Attendance;

class AttendanceService
{
    public function getAll()
    {
        return Attendance::with('school')->get(10);
    }

    public function create(array $data)
    {
        return Attendance::create($data);
    }

    public function update(Attendance $attendance, array $data)
    {
        $attendance->update($data);
        return $attendance;
    }

    public function delete(Attendance $attendance)
    {
        return $attendance->delete();
    }

    public function getBySchool($school)
    {
        return Attendance::with('school')->where('school_id', $school)->get();
    }
}
