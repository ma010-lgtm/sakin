import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class DhikrScreen extends StatefulWidget {
  const DhikrScreen({super.key});

  @override
  State<DhikrScreen> createState() => _DhikrScreenState();
}

class _DhikrScreenState extends State<DhikrScreen>
    with TickerProviderStateMixin {
  // 🌸 COLORES DINÁMICOS (Se conectan a tu AppTheme)
  Color get bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get accentColor => Theme.of(context).primaryColor;
  Color get darkSlate =>
      Theme.of(context).textTheme.displayLarge?.color ??
      const Color(0xFF2C363F);
  Color get textSec =>
      Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFFA6A6A6);
  Color get cardColor => Theme.of(context).cardTheme.color ?? Colors.white;
  Color get borderColor => Theme.of(context).dividerColor;

  // ESTADO DEL TASBIH
  int _currentCount = 0;
  int _targetCount = 33;

  final List<Map<String, String>> _dhikrList = [
    {
      'arabic': 'سُبْحَانَ ٱللَّٰهِ',
      'translit': 'SubhanAllah',
      'meaning': 'Gloria a Allah',
    },
    {
      'arabic': 'ٱلْحَمْدُ لِلَّٰهِ',
      'translit': 'Alhamdulillah',
      'meaning': 'Alabado sea Allah',
    },
    {
      'arabic': 'ٱللَّٰهُ أَكْبَرُ',
      'translit': 'Allahu Akbar',
      'meaning': 'Allah es el más grande',
    },
    {
      'arabic': 'أَسْتَغْفِرُ اللَّهَ',
      'translit': 'Astaghfirullah',
      'meaning': 'Busco el perdón de Allah',
    },
    {
      'arabic': 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
      'translit': 'La ilaha illa Allah',
      'meaning': 'No hay más deidad que Allah',
    },
  ];

  late Map<String, String> _selectedDhikr;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _selectedDhikr = _dhikrList[0];
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onTapCounter() {
    setState(() {
      _currentCount++;
      HapticFeedback.lightImpact();
      if (_targetCount != 0 && _currentCount >= _targetCount) {
        _currentCount = 0;
        HapticFeedback.vibrate();
      }
    });
    _pulseController.forward().then((_) => _pulseController.reverse());
  }

  void _showDhikrSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 15),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'CHOOSE DHIKR',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: darkSlate,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: _dhikrList.length,
                    itemBuilder: (context, index) {
                      final dhikr = _dhikrList[index];
                      final isSelected = _selectedDhikr == dhikr;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 8,
                        ),
                        title: Text(
                          dhikr['arabic']!,
                          style: TextStyle(fontSize: 22, color: darkSlate),
                          textAlign: TextAlign.right,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dhikr['translit']!,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 16,
                                color: isSelected ? accentColor : darkSlate,
                                fontWeight:
                                    isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                              ),
                            ),
                            Text(
                              dhikr['meaning']!,
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: textSec,
                              ),
                            ),
                          ],
                        ),
                        trailing:
                            isSelected
                                ? Icon(
                                  Icons.check_circle_rounded,
                                  color: accentColor,
                                )
                                : const SizedBox.shrink(),
                        onTap: () {
                          setState(() {
                            _selectedDhikr = dhikr;
                            _currentCount = 0;
                          });
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTapCounter,
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 30, right: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.refresh_rounded,
                        color: textSec,
                        size: 22,
                      ),
                      onPressed: () => setState(() => _currentCount = 0),
                      tooltip: 'Reset',
                    ),
                    GestureDetector(
                      onTap: _showDhikrSelector,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.list_rounded,
                              color: accentColor,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Select Dhikr',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: darkSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    Text(
                      _selectedDhikr['arabic']!,
                      style: TextStyle(
                        fontSize: 42,
                        color: darkSlate,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _selectedDhikr['translit']!,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontStyle: FontStyle.italic,
                        color: accentColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedDhikr['meaning']!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: textSec,
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              ScaleTransition(
                scale: _pulseAnimation,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value:
                            _targetCount == 0
                                ? 1.0
                                : _currentCount / _targetCount,
                        strokeWidth: 2,
                        backgroundColor: accentColor.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cardColor,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.15),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentCount.toString(),
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 70,
                            fontWeight: FontWeight.w300,
                            color: darkSlate,
                            height: 1.1,
                          ),
                        ),
                        if (_targetCount != 0)
                          Text(
                            '/ $_targetCount',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: textSec,
                              letterSpacing: 2,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 1),

              Text(
                'SET TARGET',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: textSec,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTargetPill(33, '33'),
                  const SizedBox(width: 15),
                  _buildTargetPill(99, '99'),
                  const SizedBox(width: 15),
                  _buildTargetPill(100, '100'),
                  const SizedBox(width: 15),
                  _buildTargetPill(0, '∞'),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetPill(int target, String label) {
    bool isSelected = _targetCount == target;
    return GestureDetector(
      onTap: () {
        setState(() {
          _targetCount = target;
          _currentCount = 0;
        });
        HapticFeedback.selectionClick();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? accentColor : borderColor),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: accentColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                  : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? cardColor : darkSlate,
          ),
        ),
      ),
    );
  }
}
