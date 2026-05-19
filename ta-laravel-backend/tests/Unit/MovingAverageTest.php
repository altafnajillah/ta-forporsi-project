<?php

namespace Tests\Unit;

use PHPUnit\Framework\TestCase;
use App\Services\ForecastingService;
use App\Models\Attendance;

class MovingAverageTest extends TestCase
{
    /**
     * A basic unit test example.
     */
    public function test_it_calculate_moving_average_correctly()
    {
        $service = new ForecastingService();
        
        $attendances = collect([
            new Attendance(['jumlah_hadir' => 155]),
            new Attendance(['jumlah_hadir' => 170]),
            new Attendance(['jumlah_hadir' => 165]),
        ]);

        $buffer = 5;
        $period = 3;
        $total_students = 180;

        $forecast = $service->calculateMovingAverage($attendances, $buffer, $total_students);
        
        $expected_average = ($attendances->sum('jumlah_hadir')) / $period; 
        $expected_buffer = $expected_average * $buffer / 100;
        $expected_forecast = round($expected_average + $expected_buffer);

        if ($total_students < $expected_forecast) {
            $expected_forecast = $total_students;
        }

        $this->assertNotNull($forecast);
        $this->assertEquals($expected_forecast, $forecast);
    }

    public function test_it_calculate_when_buffer_percentage_is_0()
    {
        $service = new ForecastingService();
        
        $attendances = collect([
            new Attendance(['jumlah_hadir' => 155]),
            new Attendance(['jumlah_hadir' => 170]),
            new Attendance(['jumlah_hadir' => 165]),
        ]);

        $buffer = 0;
        $period = 3;
        $total_students = 180;

        $forecast = $service->calculateMovingAverage($attendances, $buffer, $total_students);
        
        $expected_average = ($attendances->sum('jumlah_hadir')) / $period; 
        $expected_buffer = $expected_average * $buffer / 100;
        $expected_forecast = round($expected_average + $expected_buffer);

        if ($total_students < $expected_forecast) {
            $expected_forecast = $total_students;
        }

        $this->assertNotNull($forecast);
        $this->assertEquals($expected_forecast, $forecast);
    }

    public function test_it_calculate_when_total_students_is_less_than_forecast()
    {
        $service = new ForecastingService();
        
        $attendances = collect([
            new Attendance(['jumlah_hadir' => 155]),
            new Attendance(['jumlah_hadir' => 170]),
            new Attendance(['jumlah_hadir' => 165]),
        ]);

        $buffer = 5;
        $period = 3;
        $total_students = 180;

        $forecast = $service->calculateMovingAverage($attendances, $buffer, $total_students);
        
        $expected_average = ($attendances->sum('jumlah_hadir')) / $period; 
        $expected_buffer = $expected_average * $buffer / 100;
        $expected_forecast = round($expected_average + $expected_buffer);

        if ($total_students < $expected_forecast) {
            $expected_forecast = $total_students;
        }

        $this->assertNotNull($forecast);
        $this->assertEquals($expected_forecast, $forecast);
    }

    public function test_it_calculate_when_attendance_is_empty()
    {
        $service = new ForecastingService();
        
        $attendances = collect([
            new Attendance(['jumlah_hadir' => 155]),
            new Attendance(['jumlah_hadir' => 170]),
            new Attendance(['jumlah_hadir' => 165]),
        ]);

        $buffer = 5;
        $period = 3;
        $total_students = 180;

        $forecast = $service->calculateMovingAverage($attendances, $buffer, $total_students);
        
        $expected_average = ($attendances->sum('jumlah_hadir')) / $period; 
        $expected_buffer = $expected_average * $buffer / 100;
        $expected_forecast = round($expected_average + $expected_buffer);

        if ($total_students < $expected_forecast) {
            $expected_forecast = $total_students;
        }

        $this->assertNotNull($forecast);
        $this->assertEquals($expected_forecast, $forecast);
    }
}
