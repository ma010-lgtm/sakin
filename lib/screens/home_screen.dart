import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // ===========================================================================
  // 1. CONFIGURACIÓN Y ESTADO DE MÓDULOS
  // ===========================================================================

  // El orden maestro que la usuaria puede cambiar arrastrando
  final List<String> _activeModules = [
    'header_greeting',
    'quick_prayer_card',
    'mood_tracker',
    'daily_inspiration',
    'water_tracker',
    'dhikr_mini_stats',
    'quran_journey',
    'sunnah_habits',
  ];

  // Datos simulados (En una fase posterior se conectarían a una base de datos)
  double waterGlassCount = 3.0;
  final double waterGoal = 8.0;
  String selectedMood = '';

  // Colores dinámicos del tema actual
  Color get bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get accentColor => Theme.of(context).primaryColor;
  Color get cardColor => Theme.of(context).cardTheme.color ?? Colors.white;
  Color get textPrimary =>
      Theme.of(context).textTheme.displayLarge?.color ??
      const Color(0xFF1A1A1A);
  Color get textSecondary =>
      Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFF757575);
  Color get borderColor => Theme.of(context).dividerColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: ReorderableListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
          // Usamos el header para elementos que NO queremos que se muevan
          header: _buildStaticHeader(),
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) newIndex -= 1;
              final String item = _activeModules.removeAt(oldIndex);
              _activeModules.insert(newIndex, item);
              HapticFeedback.lightImpact();
            });
          },
          children: _activeModules.map((id) => _getModuleById(id)).toList(),
        ),
      ),
    );
  }

  // ===========================================================================
  // 2. SELECTOR DE MÓDULOS (La lógica de construcción)
  // ===========================================================================

  Widget _getModuleById(String id) {
    Widget module;
    switch (id) {
      case 'header_greeting':
        module = _buildGreetingModule();
        break;
      case 'quick_prayer_card':
        module = _buildPrayerSummary();
        break;
      case 'mood_tracker':
        module = _buildMoodTracker();
        break;
      case 'daily_inspiration':
        module = _buildDailyQuote();
        break;
      case 'water_tracker':
        module = _buildWaterTracker();
        break;
      case 'dhikr_mini_stats':
        module = _buildDhikrStats();
        break;
      case 'quran_journey':
        module = _buildQuranProgress();
        break;
      case 'sunnah_habits':
        module = _buildSunnahHabits();
        break;
      default:
        module = const SizedBox.shrink();
    }

    // Envolvemos cada módulo en un Container con Key para que el Reorderable funcione
    return Container(
      key: ValueKey(id),
      margin: const EdgeInsets.only(bottom: 24),
      child: module,
    );
  }

  // ===========================================================================
  // 3. WIDGETS DE LOS MÓDULOS (Diseño Editorial)
  // ===========================================================================

  // --- CABECERA ESTÁTICA ---
  Widget _buildStaticHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(Icons.notes_rounded, color: textPrimary, size: 22),
          Text(
            'M U S E',
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 8,
              color: textPrimary,
            ),
          ),
          CircleAvatar(
            radius: 18,
            backgroundColor: accentColor.withOpacity(0.1),
            child: Icon(Icons.person_2_outlined, color: accentColor, size: 18),
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: SALUDO POÉTICO ---
  Widget _buildGreetingModule() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          'Wednesday, 25 March',
          style: GoogleFonts.cormorantGaramond(
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: textSecondary,
          ),
        ),
        Text(
          'Peace be upon you,\nPrincess.',
          style: GoogleFonts.bodoniModa(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: textPrimary,
            height: 1.1,
          ),
        ),
      ],
    );
  }

  // --- MÓDULO: RESUMEN DE REZOS (MINIMAL) ---
  Widget _buildPrayerSummary() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NEXT PRAYER',
                style: GoogleFonts.montserrat(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: accentColor,
                ),
              ),
              Text(
                'Asr in 1h 22m',
                style: GoogleFonts.jost(fontSize: 12, color: textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
                ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'].map((p) {
                  bool isCurrent = p == 'Asr';
                  bool isDone = p == 'Fajr' || p == 'Dhuhr';
                  return Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              isDone
                                  ? accentColor
                                  : (isCurrent
                                      ? accentColor.withOpacity(0.1)
                                      : bgColor),
                          border: Border.all(
                            color:
                                isCurrent
                                    ? accentColor
                                    : (isDone ? accentColor : borderColor),
                            width: isCurrent ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child:
                              isDone
                                  ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                  : Text(
                                    p[0],
                                    style: GoogleFonts.jost(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          isCurrent
                                              ? accentColor
                                              : textSecondary,
                                    ),
                                  ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: MOOD TRACKER (JOURNALING) ---
  Widget _buildMoodTracker() {
    final moods = ['☁️', '🌸', '✨', '🌙', '🌿'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            'HOW ARE YOU FEELING?',
            style: GoogleFonts.montserrat(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: textSecondary,
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children:
              moods.map((m) {
                bool isSelected = selectedMood == m;
                return GestureDetector(
                  onTap: () => setState(() => selectedMood = m),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: isSelected ? accentColor : cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? accentColor : borderColor,
                      ),
                    ),
                    child: Center(
                      child: Text(m, style: const TextStyle(fontSize: 22)),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  // --- MÓDULO: CITA DIARIA (EDITORIAL) ---
  Widget _buildDailyQuote() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Divider(
            color: borderColor,
            indent: 80,
            endIndent: 80,
            thickness: 0.5,
          ),
          const SizedBox(height: 25),
          Text(
            '“The heart that rests in\nAllah, finds its home.”',
            textAlign: TextAlign.center,
            style: GoogleFonts.bodoniModa(
              fontSize: 26,
              fontWeight: FontWeight.w500,
              fontStyle: FontStyle.italic,
              color: textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 25),
          Divider(
            color: borderColor,
            indent: 80,
            endIndent: 80,
            thickness: 0.5,
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: WATER TRACKER (SKINCARE VIBES) ---
  Widget _buildWaterTracker() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: accentColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(35),
        border: Border.all(color: accentColor.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HYDRATION GOAL',
                  style: GoogleFonts.montserrat(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Drink for your glow.',
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  '${waterGlassCount.toInt()} / ${waterGoal.toInt()} glasses',
                  style: GoogleFonts.jost(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed:
                    () => setState(
                      () =>
                          waterGlassCount = (waterGlassCount + 1).clamp(
                            0,
                            waterGoal,
                          ),
                    ),
                icon: Icon(
                  Icons.add_circle_outline_rounded,
                  color: accentColor,
                  size: 30,
                ),
              ),
              Text(
                'Add',
                style: GoogleFonts.jost(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: DHIKR STATS ---
  Widget _buildDhikrStats() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: accentColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY TASBIH',
                  style: GoogleFonts.jost(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
                Text(
                  '120 / 300 completed',
                  style: GoogleFonts.jost(fontSize: 12, color: textSecondary),
                ),
              ],
            ),
          ),
          CircularProgressIndicator(
            value: 0.4,
            strokeWidth: 3,
            backgroundColor: borderColor,
            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
          ),
        ],
      ),
    );
  }

  // --- MÓDULO: QURAN JOURNEY ---
  Widget _buildQuranProgress() {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35),
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1584281723358-005d9337573d?q=80&w=500&auto=format&fit=crop',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: Container(
            padding: const EdgeInsets.all(24),
            color: Colors.black.withOpacity(0.3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'CURRENT SURAH',
                  style: GoogleFonts.montserrat(
                    fontSize: 9,
                    color: Colors.white70,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Al-Kahf',
                  style: GoogleFonts.bodoniModa(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Ayah 45 — 32% explored',
                  style: GoogleFonts.jost(fontSize: 12, color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- MÓDULO: HABITOS SUNNAH ---
  Widget _buildSunnahHabits() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, bottom: 12),
          child: Text(
            'TODAY\'S SUNNAH',
            style: GoogleFonts.montserrat(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: textSecondary,
            ),
          ),
        ),
        _buildHabitItem('Reading Surah Al-Kahf', true),
        _buildHabitItem('Using Miswak', false),
        _buildHabitItem('Extra Charity (Sadaqah)', false),
      ],
    );
  }

  Widget _buildHabitItem(String title, bool isDone) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDone ? accentColor.withOpacity(0.3) : borderColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isDone
                ? Icons.check_circle_rounded
                : Icons.radio_button_off_rounded,
            color: isDone ? accentColor : textSecondary.withOpacity(0.3),
            size: 20,
          ),
          const SizedBox(width: 15),
          Text(
            title,
            style: GoogleFonts.jost(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDone ? textPrimary : textSecondary,
              decoration: isDone ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}
