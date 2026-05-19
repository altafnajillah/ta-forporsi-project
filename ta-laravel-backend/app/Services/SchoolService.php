<?php

namespace App\Services;

use App\Models\School;

class SchoolService
{
    public function getAll()
    {
        return School::with('sppg')->paginate(10);
    }

    public function create(array $data)
    {
        return School::create($data);
    }

    public function update(School $school, array $data)
    {
        $school->update($data);
        return $school;
    }

    public function delete(School $school)
    {
        return $school->delete();
    }
}
