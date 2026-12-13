import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/villa_spec_model.dart';

class VillaService {
  static Future<VillaSpecModel> loadLocal() async {
    final raw = await rootBundle.loadString('assets/json/villas.json');
    return VillaSpecModel.fromJson(jsonDecode(raw));
  }

  // demain GAS - même modèle
  static Future<VillaSpecModel> loadFromGas(String url) async {
    // final res = await http.get(Uri.parse(url));
    // return VillaSpecModel.fromJson(jsonDecode(res.body));
    return loadLocal();
  }
}