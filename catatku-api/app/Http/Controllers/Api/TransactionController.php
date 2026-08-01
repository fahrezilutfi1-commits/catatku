<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TransactionController extends Controller
{
    /** Daftar transaksi milik user yang login, urut terbaru dulu. */
    public function index(Request $request)
    {
        $query = $request->user()->transactions()->orderByDesc('date')->orderByDesc('id');

        if ($request->has('type') && in_array($request->type, ['in', 'out'])) {
            $query->where('type', $request->type);
        }
        if ($request->has('category') && $request->category !== 'all') {
            $query->where('category', $request->category);
        }

        return response()->json($query->get());
    }

    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'type' => ['required', 'in:in,out'],
            'amount' => ['required', 'numeric', 'min:1'],
            'category' => ['required', 'string', 'max:100'],
            'date' => ['required', 'date'],
            'note' => ['nullable', 'string', 'max:255'],
        ]);

        if ($validator->fails()) {
            return response()->json(['message' => 'Validasi gagal', 'errors' => $validator->errors()], 422);
        }

        $transaction = $request->user()->transactions()->create($validator->validated());

        return response()->json($transaction, 201);
    }

    public function destroy(Request $request, Transaction $transaction)
    {
        if ($transaction->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Tidak diizinkan'], 403);
        }

        $transaction->delete();

        return response()->json(['message' => 'Transaksi dihapus']);
    }

    /** Ringkasan saldo, pemasukan/pengeluaran bulan ini, dan breakdown kategori. */
    public function summary(Request $request)
    {
        $userId = $request->user()->id;
        $now = now();

        $all = Transaction::where('user_id', $userId)->get();

        $balance = $all->sum(fn ($t) => $t->type === 'in' ? $t->amount : -$t->amount);

        $thisMonth = $all->filter(
            fn ($t) => $t->date->year === $now->year && $t->date->month === $now->month
        );

        $incomeMonth = $thisMonth->where('type', 'in')->sum('amount');
        $expenseMonth = $thisMonth->where('type', 'out')->sum('amount');

        $categoryBreakdown = $thisMonth->where('type', 'out')
            ->groupBy('category')
            ->map(fn ($group) => $group->sum('amount'))
            ->sortDesc();

        $savedForGoal = $all->where('type', 'out')->where('category', 'Tabungan')->sum('amount');

        return response()->json([
            'balance' => $balance,
            'income_this_month' => $incomeMonth,
            'expense_this_month' => $expenseMonth,
            'category_breakdown' => $categoryBreakdown,
            'saved_for_goal' => $savedForGoal,
        ]);
    }
}
