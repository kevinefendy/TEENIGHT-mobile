/// Utilitas membaca angka dari respons API.
///
/// Backend menyimpan `price`/`total_price` sebagai kolom `NUMERIC(12,2)`.
/// Driver `pg` mengirimnya kembali sebagai **String** (mis. `"150000.00"`),
/// bukan `num`, sehingga `int.tryParse` saja akan menghasilkan `0`.
/// Fungsi-fungsi di sini menerima keduanya: `num` maupun String desimal.
library;

/// Membaca nilai sebagai `int`, membulatkan jika berupa desimal.
int asInt(Object? value, {int fallback = 0}) {
  if (value == null) return fallback;
  if (value is num) return value.round();
  final parsed = double.tryParse(value.toString().trim());
  if (parsed == null) return fallback;
  return parsed.round();
}

/// Membaca nilai sebagai `double`.
double asDouble(Object? value, {double fallback = 0}) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  final parsed = double.tryParse(value.toString().trim());
  if (parsed == null) return fallback;
  return parsed;
}

/// Membaca nilai sebagai `int?` (null tetap null, bukan fallback).
int? asNullableInt(Object? value) {
  if (value == null) return null;
  if (value is num) return value.round();
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  final parsed = double.tryParse(text);
  return parsed?.round();
}
