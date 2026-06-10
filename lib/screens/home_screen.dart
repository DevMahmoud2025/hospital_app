import 'package:flutter/material.dart';
import '../models/medical_service.dart';
import '../services/database_service.dart';
import '../services/pdf_service.dart';
import '../services/preferences_service.dart';
import '../widgets/service_card.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  final PreferencesService prefsService;
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.prefsService,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();
  List<MedicalService> _allServices = [];
  List<MedicalService> _filteredServices = [];
  List<String> _favorites = [];

  String _searchQuery = '';
  bool _showFavoritesOnly = false;
  double _textScale = 1.0;
  bool _isDark = false;

  final TextEditingController _searchController = TextEditingController();

  final List<String> _quickTags = [
    'صيام',
    'تأمين',
    'نفقة',
    'نتيجة',
    'الدور الأرضي',
    'الدور الأول',
    'الدور الثاني',
    'الدور الثالث',
    'الدور السادس'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _textScale = widget.prefsService.getTextScale();
    _isDark = widget.prefsService.isDarkMode();
    _favorites = widget.prefsService.getFavorites();
  }

  Future<void> _loadData() async {
    final services = await _dbService.loadServices();
    setState(() {
      _allServices = services;
      _filterServices();
    });
  }

  void _filterServices() {
    List<MedicalService> temp = _allServices;

    // Search query filter
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      temp = temp.where((service) {
        final matchesName = service.name.toLowerCase().contains(query);
        final matchesDesc = service.description.toLowerCase().contains(query);
        final matchesShortDesc = service.shortDescription.toLowerCase().contains(query);
        final matchesBooking = service.bookingInfo.toLowerCase().contains(query);
        final matchesPrep = (service.medicalPrep + service.adminPrep).toLowerCase().contains(query);
        final matchesNotes = service.specialNotes.toLowerCase().contains(query);
        final matchesKeywords = service.keywords.any((kw) => kw.toLowerCase().contains(query));

        return matchesName ||
            matchesDesc ||
            matchesShortDesc ||
            matchesBooking ||
            matchesPrep ||
            matchesNotes ||
            matchesKeywords;
      }).toList();
    }

    // Favorites filter
    if (_showFavoritesOnly) {
      temp = temp.where((service) => _favorites.contains(service.id)).toList();
    }

    setState(() {
      _filteredServices = temp;
    });
  }

  Future<void> _toggleFavorite(String serviceId) async {
    await widget.prefsService.toggleFavorite(serviceId);
    setState(() {
      _favorites = widget.prefsService.getFavorites();
      _filterServices();
    });
  }

  Future<void> _updateTextScale(double value) async {
    await widget.prefsService.setTextScale(value);
    setState(() {
      _textScale = value;
    });
  }

  void _toggleTheme() {
    final newTheme = !_isDark;
    widget.prefsService.setDarkMode(newTheme);
    setState(() {
      _isDark = newTheme;
    });
    widget.onThemeToggle();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    // Responsive grid column count
    final crossAxisCount = width > 900 ? 3 : (width > 600 ? 2 : 1);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.healing, color: Colors.white, size: 28),
            const SizedBox(width: 10),
            Text(
              'دليل معهد الكبد القومي',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 20 * _textScale,
                color: Colors.white,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF0b5e7e),
        elevation: 4,
        actions: [
          // Favorites filter toggle button
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.star : Icons.star_border,
              color: Colors.white,
            ),
            tooltip: 'المفضلة',
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
                _filterServices();
              });
            },
          ),
          // Dark Mode Toggle
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
            tooltip: 'تغيير المظهر',
            onPressed: _toggleTheme,
          ),
          // Font size settings dialog trigger
          IconButton(
            icon: const Icon(Icons.format_size, color: Colors.white),
            tooltip: 'حجم الخط',
            onPressed: _showTextScaleDialog,
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // App logo
            Container(
              width: double.infinity,
              color: isDark ? const Color(0xFF0b5e7e) : const Color(0xFFF5F7FA),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Center(
                child: ClipOval(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF0b5e7e).withValues(alpha: 0.15),
                          const Color(0xFF1b7a3d).withValues(alpha: 0.15),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(
                        'assets/logo.jpeg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Search & Filters Panel
            Container(
              padding: const EdgeInsets.all(16.0),
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              child: Column(
                children: [
                  // Search Field
                  TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                        _filterServices();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'ابحث عن خدمة أو كلمة مفتاحية (صيام، تأمين، دور أول)...',
                      hintStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF0b5e7e)),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _filterServices();
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Quick tags list
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickTags.length,
                      itemBuilder: (context, index) {
                        final tag = _quickTags[index];
                        final isSelected = _searchQuery == tag;
                        return Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: ChoiceChip(
                            label: Text(
                              tag,
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 12 * _textScale,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark ? Colors.grey.shade300 : Colors.teal.shade900),
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: const Color(0xFF1b7a3d),
                            backgroundColor: isDark
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFE4F2F7),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _searchQuery = tag;
                                  _searchController.text = tag;
                                } else {
                                  _searchQuery = '';
                                  _searchController.clear();
                                }
                                _filterServices();
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            // Header stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _showFavoritesOnly ? 'الخدمات المفضلة المضافة' : 'جميع الخدمات المتوفرة (11 خدمة)',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold,
                      fontSize: 14 * _textScale,
                      color: isDark ? Colors.grey.shade400 : Colors.blueGrey.shade700,
                    ),
                  ),
                  Text(
                    'تم العثور على: ${_filteredServices.length}',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13 * _textScale,
                      color: const Color(0xFF1b7a3d),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Grid of Services
            Expanded(
              child: _filteredServices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: isDark ? Colors.blueGrey : Colors.blueGrey.shade200,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'لم نجد نتائج مطابقة لبحثك.',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 16 * _textScale,
                              color: isDark ? Colors.grey : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'تأكد من كتابة الكلمة بشكل صحيح أو استخدم الكلمات المفتاحية.',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12 * _textScale,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 120,
                        ),
                        itemCount: _filteredServices.length,
                        itemBuilder: (context, index) {
                          final service = _filteredServices[index];
                          return ServiceCard(
                            service: service,
                            isFavorite: _favorites.contains(service.id),
                            textScale: _textScale,
                            onFavoriteToggle: () => _toggleFavorite(service.id),
                            onTap: () async {
                              // Navigate to details screen
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ServiceDetailsScreen(
                                    service: service,
                                    prefsService: widget.prefsService,
                                    highlightWord: _searchQuery,
                                  ),
                                ),
                              );
                              // Re-load preferences in case favorites changed
                              setState(() {
                                _favorites = widget.prefsService.getFavorites();
                                _textScale = widget.prefsService.getTextScale();
                                _filterServices();
                              });
                            },
                            onPrint: () => PdfService.printServiceDocument(service),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Accessibility size slider dialog
  void _showTextScaleDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'تعديل حجم الخط (لكبار السن)',
                textDirection: TextDirection.rtl,
                style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'اسحب الشريط لتكبير أو تصغير نصوص التطبيق لتسهيل قراءتها.',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(fontFamily: 'Cairo', fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  Slider(
                    value: _textScale,
                    min: 1.0,
                    max: 1.8,
                    divisions: 4,
                    label: '${(_textScale * 100).round()}%',
                    activeColor: const Color(0xFF0b5e7e),
                    onChanged: (val) {
                      setDialogState(() {
                        _textScale = val;
                      });
                      _updateTextScale(val);
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('طبيعي (100%)', style: TextStyle(fontFamily: 'Cairo', fontSize: 11 * _textScale)),
                      Text('كبير جداً (180%)', style: TextStyle(fontFamily: 'Cairo', fontSize: 11 * _textScale)),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('موافق', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
