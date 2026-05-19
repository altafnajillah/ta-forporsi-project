<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreSppgRequest;
use App\Http\Requests\UpdateSppgRequest;
use App\Http\Resources\SppgResource;
use App\Models\Sppg;
use App\Services\SppgService;

class SppgController extends Controller
{
    protected $local;
    protected $sppgService;

    public function __construct(SppgService $sppgService)
    {
        $this->sppgService = $sppgService;
    }

    public function index()
    {
        $sppgs = $this->sppgService->getAll();
        return response()->json([
            'success' => true,
            'message' => 'Data SPPG berhasil diambil',
            'data' => SppgResource::collection($sppgs)->response()->getData(true)
        ]);
    }

    public function store(StoreSppgRequest $request)
    {
        $sppg = $this->sppgService->create($request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data SPPG berhasil dibuat',
            'data' => new SppgResource($sppg)
        ], 201);
    }

    public function show(Sppg $sppg)
    {
        return response()->json([
            'success' => true,
            'message' => 'Detail SPPG',
            'data' => new SppgResource($sppg)
        ]);
    }

    public function update(UpdateSppgRequest $request, Sppg $sppg)
    {
        $sppg = $this->sppgService->update($sppg, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data SPPG berhasil diperbarui',
            'data' => new SppgResource($sppg)
        ]);
    }

    public function destroy(Sppg $sppg)
    {
        $this->sppgService->delete($sppg);
        return response()->json([
            'success' => true,
            'message' => 'Data SPPG berhasil dihapus',
            'data' => null
        ]);
    }

    public function publicIndex()
    {
        $sppgs = Sppg::all();
        return response()->json([
            'success' => true,
            'message' => 'Data SPPG Publik berhasil diambil',
            'data' => SppgResource::collection($sppgs)
        ]);
    }
}
