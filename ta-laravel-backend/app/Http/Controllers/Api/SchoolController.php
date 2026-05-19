<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreSchoolRequest;
use App\Http\Requests\UpdateSchoolRequest;
use App\Http\Resources\SchoolResource;
use App\Models\School;
use App\Services\SchoolService;

class SchoolController extends Controller
{
    protected $local;
    protected $schoolService;

    public function __construct(SchoolService $schoolService)
    {
        $this->schoolService = $schoolService;
    }

    public function index()
    {
        $schools = $this->schoolService->getAll();
        return response()->json([
            'success' => true,
            'message' => 'Data Sekolah berhasil diambil',
            'data' => SchoolResource::collection($schools)->response()->getData(true)
        ]);
    }

    public function store(StoreSchoolRequest $request)
    {
        $school = $this->schoolService->create($request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Sekolah berhasil dibuat',
            'data' => new SchoolResource($school)
        ], 201);
    }

    public function show(School $school)
    {
        $school->load('sppg');
        return response()->json([
            'success' => true,
            'message' => 'Detail Sekolah',
            'data' => new SchoolResource($school)
        ]);
    }

    public function update(UpdateSchoolRequest $request, School $school)
    {
        $school = $this->schoolService->update($school, $request->validated());
        return response()->json([
            'success' => true,
            'message' => 'Data Sekolah berhasil diperbarui',
            'data' => new SchoolResource($school)
        ]);
    }

    public function destroy(School $school)
    {
        $this->schoolService->delete($school);
        return response()->json([
            'success' => true,
            'message' => 'Data Sekolah berhasil dihapus',
            'data' => null
        ]);
    }
}
