import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/medical_service.dart';

class ServicesData {
  static const String _assetPath = 'assets/services.json';

  static Future<List<MedicalService>> loadServices() async {
    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final List<dynamic> jsonResponse = jsonDecode(jsonString);
      return jsonResponse
          .map((item) => MedicalService.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      return [];
    }
  }

  static Future<MedicalService?> findServiceById(String id) async {
    final services = await loadServices();
    try {
      return services.firstWhere((service) => service.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<MedicalService> filterByKeyword(
    List<MedicalService> services,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return services;

    return services.where((service) {
      return service.name.toLowerCase().contains(normalizedQuery) ||
          service.shortDescription.toLowerCase().contains(normalizedQuery) ||
          service.description.toLowerCase().contains(normalizedQuery) ||
          service.bookingInfo.toLowerCase().contains(normalizedQuery) ||
          service.medicalPrep.toLowerCase().contains(normalizedQuery) ||
          service.adminPrep.toLowerCase().contains(normalizedQuery) ||
          service.duringProcedure.toLowerCase().contains(normalizedQuery) ||
          service.afterProcedure.toLowerCase().contains(normalizedQuery) ||
          service.specialNotes.toLowerCase().contains(normalizedQuery) ||
          service.keywords.any((keyword) => keyword.toLowerCase().contains(normalizedQuery));
    }).toList();
  }
}
