import 'package:intl/intl.dart';

final rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

String tanggalIndonesia(DateTime date) {
  return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
}

String bulanIndonesia(DateTime date) {
  return DateFormat('MMM', 'id_ID').format(date);
}
