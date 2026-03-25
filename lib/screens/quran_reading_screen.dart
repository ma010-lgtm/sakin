import 'dart:ui';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class QuranReadingScreen extends StatefulWidget {
  final int surahId;
  final String surahName;

  const QuranReadingScreen({
    super.key,
    required this.surahId,
    required this.surahName,
  });

  @override
  State<QuranReadingScreen> createState() => _QuranReadingScreenState();
}

class _QuranReadingScreenState extends State<QuranReadingScreen> {
  // ✨ COLORES DINÁMICOS DEL TEMA
  Color get bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get accentColor => Theme.of(context).primaryColor;
  Color get darkSlate =>
      Theme.of(context).textTheme.displayLarge?.color ??
      const Color(0xFF2C363F);
  Color get textSec =>
      Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFFA6A6A6);
  Color get cardColor => Theme.of(context).cardTheme.color ?? Colors.white;
  Color get borderColor => Theme.of(context).dividerColor;

  bool isHifzMode = false;
  final Set<int> revealedAyahs = {};
  bool isLoading = true;
  bool hasError = false;
  List<dynamic> arabicVerses = [];
  List<dynamic> translationVerses = [];

  @override
  void initState() {
    super.initState();
    _fetchSurah();
  }

  Future<void> _fetchSurah() async {
    final url =
        'https://api.alquran.cloud/v1/surah/${widget.surahId}/editions/quran-uthmani,en.sahih';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          arabicVerses = data['data'][0]['ayahs'];
          translationVerses = data['data'][1]['ayahs'];
          isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // --- 1. CABECERA EDITORIAL ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: darkSlate,
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        widget.surahName.toUpperCase(),
                        style: GoogleFonts.bodoniModa(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: darkSlate,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Chapter ${widget.surahId}',
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 14,
                          color: accentColor,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.auto_awesome_mosaic_rounded,
                    size: 20,
                    color: darkSlate,
                  ),
                ],
              ),
            ),

            // --- 2. HIFZ MODE SELECTOR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'REVELATION MODE',
                    style: GoogleFonts.montserrat(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                      color: isHifzMode ? accentColor : textSec,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Transform.scale(
                    scale: 0.8,
                    child: Switch(
                      value: isHifzMode,
                      activeColor: accentColor,
                      activeTrackColor: accentColor.withOpacity(0.2),
                      onChanged: (value) {
                        setState(() {
                          isHifzMode = value;
                          if (value) revealedAyahs.clear();
                        });
                        HapticFeedback.mediumImpact();
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),
            Expanded(child: _buildBodyContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    if (isLoading)
      return Center(
        child: CircularProgressIndicator(color: accentColor, strokeWidth: 1.5),
      );

    if (hasError)
      return Center(
        child: Text(
          "Connection lost...",
          style: GoogleFonts.cormorantGaramond(fontSize: 18, color: textSec),
        ),
      );

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 30),
      itemCount: arabicVerses.length,
      itemBuilder: (context, index) {
        final isBlurred = isHifzMode && !revealedAyahs.contains(index);
        final String textArabic = arabicVerses[index]['text'];
        final String textTranslation = translationVerses[index]['text'];
        final int ayahNumber = arabicVerses[index]['numberInSurah'];

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '— $ayahNumber —',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(
                      fontSize: 9,
                      color: accentColor.withOpacity(0.5),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 25),
                  GestureDetector(
                    onTap: () {
                      if (isHifzMode && isBlurred) {
                        setState(() => revealedAyahs.add(index));
                        HapticFeedback.lightImpact();
                      }
                    },
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(
                        sigmaX: isBlurred ? 8.0 : 0.0,
                        sigmaY: isBlurred ? 8.0 : 0.0,
                      ),
                      child: Text(
                        textArabic,
                        style: GoogleFonts.amiri(
                          fontSize: 28,
                          color: darkSlate,
                          height: 2.2,
                        ),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    textTranslation,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 16,
                      color: textSec,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            // ✨ LA LÍNEA ULTRA FINA QUE ACABA ANTES DE LOS BORDES ✨
            Divider(
              color: borderColor.withOpacity(0.5),
              thickness: 0.5,
              indent: 40,
              endIndent: 40,
            ),
          ],
        );
      },
    );
  }
}
