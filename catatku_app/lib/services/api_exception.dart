/// Dilempar saat request ke API gagal (validasi, auth, atau error server),
/// membawa pesan yang sudah siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
