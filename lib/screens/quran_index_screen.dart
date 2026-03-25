import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'quran_reading_screen.dart';

class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen> {
  // ✨ COLORES DINÁMICOS
  Color get bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get accentColor => Theme.of(context).primaryColor;
  Color get darkSlate =>
      Theme.of(context).textTheme.displayLarge?.color ??
      const Color(0xFF2C363F);
  Color get textSec =>
      Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFFA6A6A6);
  Color get cardColor => Theme.of(context).cardTheme.color ?? Colors.white;
  Color get borderColor => Theme.of(context).dividerColor;

  List<dynamic> _allSurahs = [];
  List<dynamic> _filteredSurahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSurahsList();
  }

  Future<void> _fetchSurahsList() async {
    const url = 'https://api.alquran.cloud/v1/surah';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _allSurahs = data['data'];
          _filteredSurahs = _allSurahs;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _runFilter(String enteredKeyword) {
    List<dynamic> results = [];
    if (enteredKeyword.isEmpty) {
      results = _allSurahs;
    } else {
      results =
          _allSurahs
              .where(
                (surah) =>
                    surah['englishName'].toLowerCase().contains(
                      enteredKeyword.toLowerCase(),
                    ) ||
                    surah['englishNameTranslation'].toLowerCase().contains(
                      enteredKeyword.toLowerCase(),
                    ),
              )
              .toList();
    }
    setState(() => _filteredSurahs = results);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. CABECERA EDITORIAL ---
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 30, 30, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'THE QURAN',
                    style: GoogleFonts.bodoniModa(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: darkSlate,
                      letterSpacing: 6,
                    ),
                  ),
                  Icon(
                    Icons.bookmark_outline_rounded,
                    color: darkSlate,
                    size: 22,
                  ),
                ],
              ),
            ),

            // --- 2. BUSCADOR MINIMALISTA ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                height: 45,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: borderColor.withOpacity(0.5)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: textSec.withOpacity(0.5),
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        onChanged: (value) => _runFilter(value),
                        decoration: InputDecoration(
                          hintText: 'Search Surah...',
                          hintStyle: GoogleFonts.cormorantGaramond(
                            fontSize: 16,
                            color: textSec.withOpacity(0.6),
                            fontStyle: FontStyle.italic,
                          ),
                          border: InputBorder.none,
                        ),
                        style: GoogleFonts.jost(fontSize: 14, color: darkSlate),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- 3. PESTAÑAS ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                children: [
                  _buildTab('Surahs', isActive: true),
                  const SizedBox(width: 25),
                  _buildTab('Juz', isActive: false),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // --- 4. LISTA DE SURAS CON LÍNEAS FINAS ---
            Expanded(
              child:
                  _isLoading
                      ? Center(
                        child: CircularProgressIndicator(
                          color: accentColor,
                          strokeWidth: 1.5,
                        ),
                      )
                      : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 40),
                        itemCount: _filteredSurahs.length,
                        separatorBuilder:
                            (context, index) => Divider(
                              color: borderColor.withOpacity(0.4),
                              thickness: 0.5,
                              indent: 30,
                              endIndent: 30,
                            ),
                        itemBuilder: (context, index) {
                          final surah = _filteredSurahs[index];
                          return _buildSurahTile(surah, context);
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String title, {required bool isActive}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: GoogleFonts.montserrat(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w400,
            color: isActive ? accentColor : textSec,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        if (isActive) Container(width: 12, height: 1, color: accentColor),
      ],
    );
  }

  Widget _buildSurahTile(Map<String, dynamic> surah, BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => QuranReadingScreen(
                  surahId: surah['number'],
                  surahName: surah['englishName'],
                ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Row(
          children: [
            Text(
              surah['number'].toString().padLeft(2, '0'),
              style: GoogleFonts.cormorantGaramond(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: textSec.withOpacity(0.4),
              ),
            ),
            const SizedBox(width: 25),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah['englishName'].toUpperCase(),
                    style: GoogleFonts.jost(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: darkSlate,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${surah['revelationType']}  •  ${surah['numberOfAyahs']} Verses'
                        .toUpperCase(),
                    style: GoogleFonts.montserrat(
                      fontSize: 8,
                      color: textSec,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              surah['name'],
              style: GoogleFonts.amiri(
                fontSize: 20,
                color: accentColor,
                fontWeight: FontWeight.w500,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}
