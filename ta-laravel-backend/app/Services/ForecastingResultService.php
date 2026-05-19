<?php

namespace App\Services;

use App\Models\ForecastingResult;

class ForecastingResultService
{
    public function getAll()
    {
        return ForecastingResult::with('school')->get();
    }

    public function create(array $data)
    {
        return ForecastingResult::create($data);
    }

    public function update(ForecastingResult $result, array $data)
    {
        $result->update($data);
        return $result;
    }

    public function delete(ForecastingResult $result)
    {
        return $result->delete();
    }

    public function getBySchool($user)
    {
        return ForecastingResult::where('school_id', $user->school_id)->get();
    }

    public function getBySppg($user)
    {
        return ForecastingResult::select('forecasting_results.*')
            ->join('schools', 'forecasting_results.school_id', '=', 'schools.id')
            ->where('schools.sppg_id', $user->sppg_id)
            ->with('school')
            ->get();
    }
}
