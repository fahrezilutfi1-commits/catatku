<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\SavingsGoalController;
use App\Http\Controllers\Api\TransactionController;
use Illuminate\Support\Facades\Route;

// Auth (publik)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Butuh login (token Sanctum)
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/user', [AuthController::class, 'me']);

    Route::get('/transactions', [TransactionController::class, 'index']);
    Route::post('/transactions', [TransactionController::class, 'store']);
    Route::delete('/transactions/{transaction}', [TransactionController::class, 'destroy']);
    Route::get('/summary', [TransactionController::class, 'summary']);

    Route::get('/savings-goal', [SavingsGoalController::class, 'show']);
    Route::put('/savings-goal', [SavingsGoalController::class, 'update']);
});
