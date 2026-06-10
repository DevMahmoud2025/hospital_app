import 'package:flutter/material.dart';

class MedicalService {
  final String id;
  final String name;
  final String iconName;
  final String shortDescription;
  final String description;
  final String bookingInfo;
  final String medicalPrep;
  final String adminPrep;
  final String duringProcedure;
  final String afterProcedure;
  final String specialNotes;
  final List<String> keywords;

  MedicalService({
    required this.id,
    required this.name,
    required this.iconName,
    required this.shortDescription,
    required this.description,
    required this.bookingInfo,
    required this.medicalPrep,
    required this.adminPrep,
    required this.duringProcedure,
    required this.afterProcedure,
    required this.specialNotes,
    required this.keywords,
  });

  factory MedicalService.fromJson(Map<String, dynamic> json) {
    return MedicalService(
      id: json['id'] as String,
      name: json['name'] as String,
      iconName: json['icon'] as String,
      shortDescription: json['shortDescription'] as String,
      description: json['description'] as String,
      bookingInfo: json['bookingInfo'] as String,
      medicalPrep: json['medicalPrep'] as String,
      adminPrep: json['adminPrep'] as String,
      duringProcedure: json['duringProcedure'] as String,
      afterProcedure: json['afterProcedure'] as String,
      specialNotes: json['specialNotes'] as String,
      keywords: List<String>.from(json['keywords'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': iconName,
      'shortDescription': shortDescription,
      'description': description,
      'bookingInfo': bookingInfo,
      'medicalPrep': medicalPrep,
      'adminPrep': adminPrep,
      'duringProcedure': duringProcedure,
      'afterProcedure': afterProcedure,
      'specialNotes': specialNotes,
      'keywords': keywords,
    };
  }

  IconData getIcon() {
    switch (iconName) {
      case 'biotech':
        return Icons.biotech; // Bone marrow biopsy, lab
      case 'directions_run':
        return Icons.directions_run; // Physical therapy
      case 'bloodtype':
        return Icons.bloodtype; // PCR
      case 'visibility':
        return Icons.visibility; // Endoscopy
      case 'radar':
        return Icons.radar; // Ultrasound / Sonar
      case 'settings_input_antenna':
        return Icons.settings_input_antenna; // Isotope Scan / Nuclear Medicine
      case 'radio':
        return Icons.radio; // MRI
      case 'healing':
        return Icons.healing; // Interventional Radiology
      case 'settings_overscan':
        return Icons.settings_overscan; // CT Scan
      case 'portrait':
        return Icons.portrait; // X-Ray
      default:
        return Icons.medical_services;
    }
  }
}
