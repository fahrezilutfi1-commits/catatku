<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\SavingsGoal;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class SavingsGoalController extends Controller
{
    public function show(Request $request)
    {
        $goal = SavingsGoal::firstOrCreate(
            ['user_id' => $request->user()->id],
            ['name' => '', 'target' => 0]
        );

        return response()->json($goal);
    }

    public function update(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => ['nullable', 'string', 'max:100'],
            'target' => ['required', 'numeric', 'min:0'],
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validasi gagal', 'errors' => $validator->errors()], 422);
        }

        $goal = SavingsGoal::updateOrCreate(
            ['user_id' => $request->user()->id],
            $validator->validated()
        );

        return response()->json($goal);
    }
}
