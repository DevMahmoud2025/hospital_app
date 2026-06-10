import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/medical_service.dart';

class DatabaseService {
  Future<List<MedicalService>> loadServices() async {
    try {
      final jsonString = await rootBundle.loadString('assets/services.json');
      final List<dynamic> jsonResponse = jsonDecode(jsonString);
      return jsonResponse.map((sec) => MedicalService.fromJson(sec)).toList();
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }
}
