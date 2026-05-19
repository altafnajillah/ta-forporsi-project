<?php

namespace App\Services;

use App\Models\Sppg;

class SppgService
{
    public function getAll()
    {
        return Sppg::paginate(10);
    }

    public function create(array $data)
    {
        return Sppg::create($data);
    }

    public function update(Sppg $sppg, array $data)
    {
        $sppg->update($data);
        return $sppg;
    }

    public function delete(Sppg $sppg)
    {
        return $sppg->delete();
    }
}
