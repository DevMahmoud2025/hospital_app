import 'package:flutter/material.dart';
import '../models/medical_service.dart';

class ServiceCard extends StatelessWidget {
  final MedicalService service;
  final bool isFavorite;
  final double textScale;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onTap;
  final VoidCallback onPrint;

  const ServiceCard({
    super.key,
    required this.service,
    required this.isFavorite,
    required this.textScale,
    required this.onFavoriteToggle,
    required this.onTap,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: isDark ? 2 : 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.blueGrey.shade800 : Colors.teal.shade50,
          width: 1,
        ),
      ),
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFE4F2F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      service.getIcon(),
                      color: const Color(0xFF0b5e7e),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      service.name,
                      style: TextStyle(
                        fontSize: 18 * textScale,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                        color: isDark ? Colors.white : const Color(0xFF0b5e7e),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isFavorite ? Icons.star : Icons.star_border,
                      color: isFavorite ? Colors.amber : Colors.grey,
                      size: 20,
                    ),
                    onPressed: onFavoriteToggle,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  service.shortDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14 * textScale,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.print, size: 20, color: Color(0xFF0b5e7e)),
                    tooltip: 'طباعة الخدمة',
                    onPressed: onPrint,
                  ),
                  Row(
                    children: [
                      Text(
                        'التفاصيل والتعليمات',
                        style: TextStyle(
                          fontSize: 12 * textScale,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1b7a3d),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: Color(0xFF1b7a3d),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
