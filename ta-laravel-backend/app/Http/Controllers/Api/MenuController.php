<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreMenuRequest;
use App\Http\Requests\UpdateMenuRequest;
use App\Http\Resources\MenuResource;
use App\Models\Menu;
use App\Services\MenuService;
use Illuminate\Http\Request;

class MenuController extends Controller
{
    protected $local;
    protected $menuService;

    public function __construct(MenuService $menuService)
    {
        $this->menuService = $menuService;
    }

    public function index()
    {
        $menus = $this->menuService->getAll();
        return response()->json([
            'success' => true,
            'message' => 'Data Menu berhasil diambil',
            'data' => MenuResource::collection($menus)->response()->getData(true)
        ]);
    }

    public function store(StoreMenuRequest $request)
    {
        $data = $request->validated();
        $data['sppg_id'] = $request->user()->sppg_id;
        $menu = $this->menuService->create($data);
        return response()->json([
            'success' => true,
            'message' => 'Data Menu berhasil dibuat',
            'data' => new MenuResource($menu)
        ], 201);
    }

    public function show(Menu $menu)
    {
        $menu->load('sppg');
        return response()->json([
            'success' => true,
            'message' => 'Detail Menu',
            'data' => new MenuResource($menu)
        ]);
    }

    public function update(UpdateMenuRequest $request, Menu $menu)
    {
        $menu = $this->menuService->update($menu, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Menu berhasil diperbarui',
            'data' => new MenuResource($menu)
        ]);
    }

    public function destroy(Menu $menu)
    {
        $this->menuService->delete($menu);
        return response()->json([
            'success' => true,
            'message' => 'Data Menu berhasil dihapus',
            'data' => null
        ]);
    }

    public function getBySppg(Request $request)
    {
        $sppg = $request->user()->sppg_id;
        $menus = $this->menuService->getBySppg($sppg);
        return response()->json([
            'success' => true,
            'message' => 'Data Menu berhasil diambil',
            'data' => MenuResource::collection($menus)
        ]);
    }

    public function publicIndex(Request $request)
    {
        $query = Menu::with('sppg');

        if ($request->has('tanggal')) {
            $query->whereDate('tanggal_saji', $request->tanggal);
        } else {
            $query->whereDate('tanggal_saji', now('Asia/Makassar')->format('Y-m-d'));
        }

        if ($request->has('sppg_id')) {
            $query->where('sppg_id', $request->sppg_id);
        }

        $menus = $query->get();

        return response()->json([
            'success' => true,
            'message' => 'Data Menu Publik berhasil diambil',
            'data' => MenuResource::collection($menus)
        ]);
    }
}
