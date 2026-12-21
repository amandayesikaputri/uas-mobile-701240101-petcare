import 'package:intl/intl.dart';

class FormatHelper {
  FormatHelper._();

  static String formatDateIso(String isoDate) {
    try {
      final parsed = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy', 'id_ID').format(parsed);
    } catch (_) {
      return isoDate;
    }
  }

  static String todayIso() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  static String formatAge(double years) {
    if (years < 1) {
      final months = (years * 12).round();
      return '$months bln';
    }
    final isWhole = years == years.roundToDouble();
    return isWhole ? '${years.toInt()} thn' : '${years.toStringAsFixed(1)} thn';
  }

  static String formatWeight(double kg, {String? species}) {
    final isBird = species?.toLowerCase() == 'burung';
    if (isBird || (kg > 0 && kg < 1)) {
      final grams = (kg * 1000).round();
      return '$grams g';
    }
    final isWhole = kg == kg.roundToDouble();
    return isWhole ? '${kg.toInt()} kg' : '${kg.toStringAsFixed(1)} kg';
  }

  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? positiveNumber(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    final normalized = value.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return '$label harus lebih dari 0';
    }
    return null;
  }
}