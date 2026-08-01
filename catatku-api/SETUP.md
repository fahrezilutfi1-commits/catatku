# Setup CatatKu API (Laravel)

## 1. Buat project Laravel baru
Di Laragon (`C:\laragon\www`), jalankan:
```
composer create-project laravel/laravel catatku-api
cd catatku-api
```

## 2. Install Laravel Sanctum (buat token login mobile)
```
composer require laravel/sanctum
php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"
```

## 3. Salin file dari folder ini ke project Laravel-mu
Timpa/copy file-file berikut ke lokasi yang sama di `catatku-api`:
```
database/migrations/2026_01_01_000001_create_transactions_table.php
database/migrations/2026_01_01_000002_create_savings_goals_table.php
app/Models/Transaction.php
app/Models/SavingsGoal.php
app/Http/Controllers/Api/AuthController.php
app/Http/Controllers/Api/TransactionController.php
app/Http/Controllers/Api/SavingsGoalController.php
routes/api.php   (timpa yang lama)
```

## 4. Edit `app/Models/User.php`
Tambahkan trait `HasApiTokens` dari Sanctum:
```php
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;
    // ...
}
```

## 5. Setup database
Buka `.env`, sesuaikan koneksi database (kalau pakai MySQL bawaan Laragon):
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=catatku
DB_USERNAME=root
DB_PASSWORD=
```
Buat database `catatku` dulu lewat HeidiSQL/phpMyAdmin di Laragon, lalu:
```
php artisan migrate
```

## 6. Jalankan server
```
php artisan serve
```
Defaultnya jalan di `http://127.0.0.1:8000`.

> Kalau testing dari **emulator Android**, ganti base URL di Flutter jadi `http://10.0.2.2:8000/api`
> (karena `localhost` di emulator merujuk ke emulator itu sendiri, bukan komputermu).
> Kalau testing dari **HP fisik** yang konek WiFi sama seperti laptop, pakai IP lokal laptop, misal `http://192.168.1.5:8000/api`.

## 7. Test API pakai Postman/Thunder Client
- `POST /api/register` — body: `name`, `email`, `password`, `password_confirmation`
- `POST /api/login` — body: `email`, `password`
- Simpan `token` dari response, pakai di header `Authorization: Bearer <token>` untuk endpoint lain
- `GET /api/transactions`
- `POST /api/transactions` — body: `type` (in/out), `amount`, `category`, `date`, `note`
- `DELETE /api/transactions/{id}`
- `GET /api/summary`
- `GET /api/savings-goal`
- `PUT /api/savings-goal` — body: `name`, `target`

## 8. Push ke GitHub
Sesuai instruksi dosen, satu repo isi Laravel + Flutter:
```
catatku/
├── catatku-api/       (project Laravel)
└── catatku_app/       (project Flutter)
```
Buat `.gitignore` di root repo supaya folder `vendor/`, `node_modules/`, `.env`, dan `build/` tidak ikut ke-push.
