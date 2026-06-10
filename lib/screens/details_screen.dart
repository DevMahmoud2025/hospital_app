import 'package:flutter/material.dart';
import '../models/medical_service.dart';
import '../services/pdf_service.dart';
import '../services/preferences_service.dart';
import '../utils/share_utils.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final MedicalService service;
  final PreferencesService prefsService;
  final String highlightWord;

  const ServiceDetailsScreen({
    super.key,
    required this.service,
    required this.prefsService,
    this.highlightWord = '',
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  double _textScale = 1.0;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _textScale = widget.prefsService.getTextScale();
    _isFavorite = widget.prefsService.isFavorite(widget.service.id);
  }

  Future<void> _toggleFavorite() async {
    await widget.prefsService.toggleFavorite(widget.service.id);
    setState(() {
      _isFavorite = widget.prefsService.isFavorite(widget.service.id);
    });
  }

  Future<void> _updateTextScale(double scale) async {
    await widget.prefsService.setTextScale(scale);
    setState(() {
      _textScale = scale;
    });
  }

  Widget _buildHighlightText(String text, TextStyle baseStyle) {
    final query = widget.highlightWord.trim().toLowerCase();
    final scaledStyle = baseStyle.copyWith(
      fontSize: (baseStyle.fontSize ?? 14) * _textScale,
      fontFamily: 'Cairo',
    );

    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: scaledStyle,
        textDirection: TextDirection.rtl,
      );
    }

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    int start = 0;
    int index = lowerText.indexOf(query, start);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.yellow,
          color: Colors.black,
        ),
      ));

      start = index + query.length;
      index = lowerText.indexOf(query, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }

    return RichText(
      textDirection: TextDirection.rtl,
      text: TextSpan(
        style: scaledStyle,
        children: spans,
      ),
    );
  }

  Widget _buildSectionTile({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
    bool initiallyExpanded = true,
  }) {
    if (content.trim().isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.blueGrey.shade800 : Colors.teal.shade50,
          width: 1,
        ),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 16 * _textScale,
            color: isDark ? Colors.white : const Color(0xFF0b5e7e),
          ),
        ),
        iconColor: color,
        childrenPadding: const EdgeInsets.all(16).copyWith(top: 0),
        children: [
          const Divider(height: 1),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: _buildHighlightText(
              content,
              TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade800,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7F9),
      appBar: AppBar(
        title: Text(
          widget.service.name,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 18 * _textScale,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF0b5e7e),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.star : Icons.star_border,
              color: _isFavorite ? Colors.amber : Colors.white,
            ),
            tooltip: 'حفظ بالمفضلة',
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0b5e7e),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.print, size: 20),
                      label: Text(
                        'طباعة / حفظ PDF',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * _textScale,
                        ),
                      ),
                      onPressed: () => PdfService.printServiceDocument(widget.service),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1b7a3d),
                        side: const BorderSide(color: Color(0xFF1b7a3d), width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.share, size: 20),
                      label: Text(
                        'مشاركة التعليمات',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          fontSize: 13 * _textScale,
                        ),
                      ),
                      onPressed: () => ShareUtils.shareServiceInstructions(widget.service),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                border: Border.all(
                  color: isDark ? Colors.blueGrey.shade800 : Colors.teal.shade50,
                  width: 0.5,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.format_size, size: 20, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(
                    'تعديل حجم خط القراءة:',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12 * _textScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _textScale,
                      min: 1.0,
                      max: 1.8,
                      divisions: 4,
                      activeColor: const Color(0xFF0b5e7e),
                      onChanged: _updateTextScale,
                    ),
                  ),
                  Text(
                    '${(_textScale * 100).round()}%',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12 * _textScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                              : [const Color(0xFFE4F2F7), Colors.white],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.blueGrey.shade800 : Colors.teal.shade100,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF0F172A) : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              widget.service.getIcon(),
                              color: const Color(0xFF0b5e7e),
                              size: 40,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.service.name,
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20 * _textScale,
                                    color: isDark ? Colors.white : const Color(0xFF0b5e7e),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'دليل الخدمات الطبية بمعهد الكبد',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontSize: 12 * _textScale,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _buildSectionTile(
                      icon: Icons.info_outline,
                      title: '📌 ما هي الخدمة؟',
                      content: widget.service.description,
                      color: const Color(0xFF0b5e7e),
                    ),
                    _buildSectionTile(
                      icon: Icons.calendar_month_outlined,
                      title: '📅 متى وكيف أحجز؟',
                      content: widget.service.bookingInfo,
                      color: const Color(0xFF1b7a3d),
                    ),
                    _buildSectionTile(
                      icon: Icons.health_and_safety_outlined,
                      title: '📋 التحضير الطبي والاداري والمستندات',
                      content:
                          'التحضير الطبي:\n${widget.service.medicalPrep}\n\nالتحضير الإداري والأدوار والمستندات:\n${widget.service.adminPrep}',
                      color: Colors.orange.shade800,
                    ),
                    _buildSectionTile(
                      icon: Icons.medical_services_outlined,
                      title: '🩺 ماذا سيحدث أثناء الإجراء؟',
                      content: widget.service.duringProcedure,
                      color: Colors.blue.shade700,
                    ),
                    _buildSectionTile(
                      icon: Icons.timer_outlined,
                      title: '⏱️ بعد الإجراء والنتائج',
                      content: widget.service.afterProcedure,
                      color: Colors.purple.shade700,
                    ),
                    _buildSectionTile(
                      icon: Icons.lightbulb_outline,
                      title: '💡 ملاحظات وتفاصيل خاصة',
                      content: widget.service.specialNotes,
                      color: Colors.red.shade700,
                      initiallyExpanded: false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
