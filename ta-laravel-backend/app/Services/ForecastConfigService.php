<?php

namespace App\Services;

use App\Models\ForecastConfig;

class ForecastConfigService
{
    public function getAll()
    {
        return ForecastConfig::paginate(10);
    }

    public function create(array $data)
    {
        return ForecastConfig::create($data);
    }

    public function update(ForecastConfig $config, array $data)
    {
        $config->update($data);
        return $config;
    }

    public function delete(ForecastConfig $config)
    {
        return $config->delete();
    }
}
