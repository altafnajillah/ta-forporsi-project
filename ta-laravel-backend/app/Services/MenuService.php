<?php

namespace App\Services;

use App\Models\Menu;

class MenuService
{
    public function getAll()
    {
        return Menu::with('sppg')->get();
    }

    public function create(array $data)
    {
        return Menu::create($data);
    }

    public function update(Menu $menu, array $data)
    {
        $menu->update($data);

        return $menu;
    }

    public function delete(Menu $menu)
    {
        return $menu->delete();
    }

    public function getBySppg($sppg)
    {
        return Menu::with('sppg')->where('sppg_id', $sppg)->get();
    }
}
