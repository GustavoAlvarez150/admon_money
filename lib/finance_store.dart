import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'finance_data.dart';

class FinanceStore {
  static const _storageKey = 'mi_dinero_finance_data_v1';

  Future<FinanceData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return const FinanceData();
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('El formato guardado no es válido.');
    }
    return FinanceData.fromJson(decoded);
  }

  Future<void> save(FinanceData data) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(data.toJson()),
    );
    if (!saved) {
      throw StateError('El dispositivo no confirmó el guardado de datos.');
    }
  }
}
