<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StorePortionRequestRequest;
use App\Http\Requests\UpdatePortionRequestRequest;
use App\Http\Resources\PortionRequestResource;
use App\Models\PortionRequest;
use App\Services\PortionRequestService;
use Illuminate\Http\Request;

class PortionRequestController extends Controller
{
    protected $local;
    protected $portionRequestService;

    public function __construct(PortionRequestService $portionRequestService)
    {
        $this->portionRequestService = $portionRequestService;
    }

    public function index()
    {
        $requests = $this->portionRequestService->getAll();
        return response()->json([
            'success' => true,
            'message' => 'Data Permintaan Porsi berhasil diambil',
            'data' => PortionRequestResource::collection($requests)->response()->getData(true)
        ]);
    }

    public function store(StorePortionRequestRequest $request)
    {
        $data = $request->validated();
        $data['school_id'] = $request->user()->school_id;
        $portionReq = $this->portionRequestService->create($data);
        return response()->json([
            'success' => true,
            'message' => 'Data Permintaan Porsi berhasil dibuat',
            'data' => new PortionRequestResource($portionReq)
        ], 201);
    }

    public function show(Request $request, PortionRequest $portion_request)
    {
        $portion_request->load('school');

        if ($request->user()->role === 'admin_sekolah') {
            if ($request->user()->school_id !== $portion_request->school_id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki akses untuk melihat data ini',
                    'data' => null
                ], 403);
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Detail Permintaan Porsi',
            'data' => new PortionRequestResource($portion_request)
        ]);
    }

    public function update(UpdatePortionRequestRequest $request, PortionRequest $portion_request)
    {
        $portion_request = $this->portionRequestService->update($portion_request, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Permintaan Porsi berhasil diperbarui',
            'data' => new PortionRequestResource($portion_request)
        ]);
    }

    public function destroy(PortionRequest $portion_request)
    {
        $this->portionRequestService->delete($portion_request);
        return response()->json([
            'success' => true,
            'message' => 'Data Permintaan Porsi berhasil dihapus',
            'data' => null
        ]);
    }

    public function getBySchool(Request $request)
    {
        $user = $request->user();

        $requests = $this->portionRequestService->getBySchool($user);

        return response()->json([
            'success' => true,
            'message' => 'Data Permintaan Porsi berhasil diambil',
            'data' => PortionRequestResource::collection($requests)->response()->getData(true)
        ]);
    }

    public function getBySppg(Request $request)
    {
        $user = $request->user();

        $results = $this->portionRequestService->getBySppg($user);

        return response()->json([
            'success' => true,
            'message' => 'Data Hasil Peramalan berdasarkan sppg',
            'data' => PortionRequestResource::collection($results)->response()->getData(true)
        ]);
    }
}
