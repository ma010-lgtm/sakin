import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';
import 'dart:async';

class SalatScreen extends StatefulWidget {
  const SalatScreen({super.key});

  @override
  State<SalatScreen> createState() => _SalatScreenState();
}

class _SalatScreenState extends State<SalatScreen> {
  // 🌸 COLORES DINÁMICOS (Se actualizan con la varita mágica)
  Color get bgColor => Theme.of(context).scaffoldBackgroundColor;
  Color get accentColor => Theme.of(context).primaryColor;
  Color get darkSlate =>
      Theme.of(context).textTheme.displayLarge?.color ??
      const Color(0xFF1A2232);
  Color get textSec =>
      Theme.of(context).textTheme.bodyMedium?.color ?? const Color(0xFFA6A6A6);
  Color get cardColor => Theme.of(context).cardTheme.color ?? Colors.white;
  Color get borderColor => Theme.of(context).dividerColor;

  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;
  String _locationName = "Cargando...";
  String _currentPrayerName = "Cargando...";
  String _countdownText = "--:--:--";
  Timer? _timer;

  Map<String, String> _prayerTimes = {
    'Fajr': '--:--',
    'Dhuhr': '--:--',
    'Asr': '--:--',
    'Maghrib': '--:--',
    'Isha': '--:--',
  };

  Map<String, DateTime?> _prayerActualDateTimes = {};
  Map<String, Map<String, bool>> _history = {};
  Map<String, bool> alarms = {
    'Fajr': true,
    'Dhuhr': false,
    'Asr': true,
    'Maghrib': false,
    'Isha': true,
  };

  Map<String, bool> get _currentDayChecks {
    String dateKey = DateFormat('yyyy-MM-dd').format(_selectedDate);
    if (!_history.containsKey(dateKey)) {
      _history[dateKey] = {
        'Fajr': false,
        'Dhuhr': false,
        'Asr': false,
        'Maghrib': false,
        'Isha': false,
      };
    }
    return _history[dateKey]!;
  }

  double get prayerProgress {
    int count = _currentDayChecks.values.where((v) => v).length;
    return (count / 5).clamp(0.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    _initLocationAndPrayers();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ⏳ MOTOR DE CUENTA ATRÁS
  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      DateTime now = DateTime.now();
      DateTime? nextTime;
      String nextName = '';

      if (_selectedDate.day == now.day &&
          _selectedDate.month == now.month &&
          _selectedDate.year == now.year) {
        for (var entry in _prayerActualDateTimes.entries) {
          if (entry.value != null && entry.value!.isAfter(now)) {
            nextTime = entry.value;
            nextName = entry.key;
            break;
          }
        }
        if (nextTime != null) {
          Duration diff = nextTime.difference(now);
          String h = diff.inHours.toString().padLeft(2, '0');
          String m = (diff.inMinutes % 60).toString().padLeft(2, '0');
          String s = (diff.inSeconds % 60).toString().padLeft(2, '0');
          setState(() {
            _countdownText = "-$h:$m:$s";
            _currentPrayerName = nextName;
          });
        } else {
          setState(() {
            _countdownText = "All Done";
            _currentPrayerName = "Isha";
          });
        }
      } else {
        setState(() {
          if (_selectedDate.isBefore(now)) {
            _countdownText = "Completed";
            _currentPrayerName = "Isha";
          } else {
            _countdownText = "Upcoming";
            _currentPrayerName = "Fajr";
          }
        });
      }
    });
  }

  // 🌍 GPS Y HORARIOS
  Future<void> _initLocationAndPrayers() async {
    double lat = 36.7213;
    double lng = -4.4214;
    String locName = "Málaga, Spain";
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied)
        permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.low,
          timeLimit: const Duration(seconds: 3),
        );
        lat = position.latitude;
        lng = position.longitude;
        List<Placemark> placemarks = await placemarkFromCoordinates(
          lat,
          lng,
        ).timeout(const Duration(seconds: 3));
        if (placemarks.isNotEmpty)
          locName = "${placemarks[0].locality}, ${placemarks[0].country}";
      }
    } catch (e) {
      debugPrint("Usando Plan B (Málaga). Error GPS: $e");
    }

    final coordinates = Coordinates(lat, lng);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;
    final dateComponents = DateComponents(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final prayerTimesCalculator = PrayerTimes(
      coordinates,
      dateComponents,
      params,
    );
    final format = DateFormat.jm();

    if (!mounted) return;

    setState(() {
      _locationName = locName;
      _prayerTimes = {
        'Fajr': format.format(prayerTimesCalculator.fajr),
        'Dhuhr': format.format(prayerTimesCalculator.dhuhr),
        'Asr': format.format(prayerTimesCalculator.asr),
        'Maghrib': format.format(prayerTimesCalculator.maghrib),
        'Isha': format.format(prayerTimesCalculator.isha),
      };
      _prayerActualDateTimes = {
        'Fajr': prayerTimesCalculator.fajr,
        'Dhuhr': prayerTimesCalculator.dhuhr,
        'Asr': prayerTimesCalculator.asr,
        'Maghrib': prayerTimesCalculator.maghrib,
        'Isha': prayerTimesCalculator.isha,
      };
      _isLoading = false;
    });
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
      _isLoading = true;
    });
    _initLocationAndPrayers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child:
            _isLoading
                ? Center(child: CircularProgressIndicator(color: accentColor))
                : Column(
                  children: [
                    _buildAestheticHeader(),
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(
                          left: 24,
                          right: 24,
                          bottom: 40,
                          top: 0,
                        ),
                        children: [
                          _buildPillCard(
                            'Fajr',
                            _prayerTimes['Fajr']!,
                            Icons.wb_twilight,
                          ),
                          _buildPillCard(
                            'Dhuhr',
                            _prayerTimes['Dhuhr']!,
                            Icons.wb_sunny,
                          ),
                          _buildPillCard(
                            'Asr',
                            _prayerTimes['Asr']!,
                            Icons.wb_sunny_outlined,
                          ),
                          _buildPillCard(
                            'Maghrib',
                            _prayerTimes['Maghrib']!,
                            Icons.brightness_3,
                          ),
                          _buildPillCard(
                            'Isha',
                            _prayerTimes['Isha']!,
                            Icons.nights_stay,
                          ),
                          const SizedBox(height: 30),
                          Center(
                            child: Text(
                              'P R A Y E R   T R A C K E R',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: accentColor,
                                letterSpacing: 3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildBottomStatsCard(),
                          const SizedBox(height: 15),
                          _buildWeeklyTrackerCard(),
                          const SizedBox(height: 15),
                          _buildMonthlyTrackerCard(),
                        ],
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildAestheticHeader() {
    final gregorianDate =
        DateFormat('EEEE, d MMM yyyy').format(_selectedDate).toUpperCase();
    int hijriDayOffset = _selectedDate.difference(DateTime.now()).inDays;
    int simulatedHijriDay = (26 + hijriDayOffset).clamp(1, 30);

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 15),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: accentColor,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _locationName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: darkSlate,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 2),
                    child: Text(
                      'Muslim World League',
                      style: GoogleFonts.poppins(fontSize: 10, color: textSec),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentColor.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.explore_outlined, color: accentColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Qibla',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          if (_currentPrayerName.isNotEmpty) ...[
            Text(
              _currentPrayerName.toUpperCase(),
              style: GoogleFonts.playfairDisplay(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: accentColor,
                letterSpacing: 2,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _prayerTimes[_currentPrayerName] ?? '--:--',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: darkSlate,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _countdownText,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textSec,
                letterSpacing: 1,
              ),
            ),
          ] else ...[
            const SizedBox(height: 85),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => _changeDate(-1),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.arrow_back_ios_rounded,
                    size: 14,
                    color: textSec,
                  ),
                ),
              ),
              const SizedBox(width: 25),
              Column(
                children: [
                  Text(
                    gregorianDate,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: darkSlate,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ramadan $simulatedHijriDay, 1447 AH',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: accentColor,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 25),
              GestureDetector(
                onTap: () => _changeDate(1),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: textSec,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomStatsCard() {
    int completedCount = _currentDayChecks.values.where((v) => v).length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 25),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: prayerProgress,
                  strokeWidth: 6,
                  backgroundColor: accentColor.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '$completedCount/5',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: darkSlate,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildMiniBar(
                _currentDayChecks['Fajr']! ? 1.0 : 0.25,
                isActive: _currentDayChecks['Fajr']!,
              ),
              const SizedBox(width: 8),
              _buildMiniBar(
                _currentDayChecks['Dhuhr']! ? 1.0 : 0.25,
                isActive: _currentDayChecks['Dhuhr']!,
              ),
              const SizedBox(width: 8),
              _buildMiniBar(
                _currentDayChecks['Asr']! ? 1.0 : 0.25,
                isActive: _currentDayChecks['Asr']!,
              ),
              const SizedBox(width: 8),
              _buildMiniBar(
                _currentDayChecks['Maghrib']! ? 1.0 : 0.25,
                isActive: _currentDayChecks['Maghrib']!,
              ),
              const SizedBox(width: 8),
              _buildMiniBar(
                _currentDayChecks['Isha']! ? 1.0 : 0.25,
                isActive: _currentDayChecks['Isha']!,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBar(double heightPercentage, {bool isActive = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutQuart,
      width: 8,
      height: 40 * heightPercentage,
      decoration: BoxDecoration(
        color: isActive ? accentColor : accentColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildWeeklyTrackerCard() {
    final List<String> days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final List<double> progress = [1.0, 1.0, 0.8, 1.0, 1.0, 0.4, 0.0];
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'This Week',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: darkSlate,
                ),
              ),
              Text(
                'Perfect Streak! 🔥',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              return Column(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      value: progress[index],
                      strokeWidth: 3,
                      backgroundColor: accentColor.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress[index] == 1.0
                            ? accentColor
                            : accentColor.withOpacity(0.4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    days[index],
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: index == 5 ? darkSlate : textSec,
                      fontWeight:
                          index == 5 ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTrackerCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_graph_rounded, color: accentColor),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly Consistency',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: darkSlate,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: 0.85,
                    backgroundColor: accentColor.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'You are doing 15% better than last month.',
                  style: GoogleFonts.poppins(fontSize: 11, color: textSec),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '85%',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: darkSlate,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillCard(String name, String time, IconData icon) {
    bool isCompleted = _currentDayChecks[name] ?? false;
    bool isAlarmOn = alarms[name] ?? false;
    bool isCurrent =
        name.toUpperCase() == _currentPrayerName.toUpperCase() &&
        _selectedDate.day == DateTime.now().day;
    bool isFuturePrayer = false;
    if (_prayerActualDateTimes[name] != null)
      isFuturePrayer = _prayerActualDateTimes[name]!.isAfter(DateTime.now());

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color:
            isCompleted
                ? accentColor
                : (isCurrent ? accentColor.withOpacity(0.05) : cardColor),
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color:
              isCurrent
                  ? accentColor
                  : (isCompleted ? accentColor : borderColor),
          width: isCurrent ? 1.4 : 0.8,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: isCompleted ? cardColor : accentColor, size: 18),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted ? cardColor : darkSlate,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  time,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: isCompleted ? cardColor.withOpacity(0.8) : textSec,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isAlarmOn
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            color:
                isAlarmOn
                    ? (isCompleted ? cardColor : accentColor)
                    : (isCompleted ? Colors.white24 : borderColor),
            size: 18,
          ),
          const SizedBox(width: 14),
          Container(
            width: 0.5,
            height: 20,
            color: isCompleted ? Colors.white38 : borderColor,
          ),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: () {
              if (isFuturePrayer) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'This prayer time has not arrived yet.',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    backgroundColor: darkSlate,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
                return;
              }
              setState(() => _currentDayChecks[name] = !isCompleted);
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? cardColor : Colors.transparent,
                border: Border.all(
                  color: isCompleted ? cardColor : accentColor.withOpacity(0.3),
                  width: 1.2,
                ),
              ),
              child:
                  isCompleted
                      ? Icon(Icons.check_rounded, color: accentColor, size: 14)
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}
