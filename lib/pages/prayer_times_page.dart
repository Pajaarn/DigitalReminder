import 'package:flutter/material.dart';
import '../services/prayer_service.dart';
import '../widgets/bottom_navbar.dart';
import 'home_page.dart';
import 'calculator_page.dart';
import 'portfolio_page.dart';

class PrayerTimesPage extends StatefulWidget {
  const PrayerTimesPage({super.key});

  @override
  State<PrayerTimesPage> createState() => _PrayerTimesPageState();
}

class _PrayerTimesPageState extends State<PrayerTimesPage> {
  final PrayerService _prayerService = PrayerService();

  List<dynamic> provinsiList = [];
  List<dynamic> kabKotaList = [];

  String? selectedProvinsi;
  String? selectedKabKota;

  Map<String, dynamic>? prayerData;
  Map<String, dynamic>? todayPrayer;

  bool isLoadingProvinsi = true;
  bool isLoadingKabKota = false;
  bool isLoadingPrayer = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProvinsi();
  }

  Future<void> loadProvinsi() async {
    try {
      setState(() {
        isLoadingProvinsi = true;
        errorMessage = null;
      });

      provinsiList = await _prayerService.getProvinsi();

      setState(() {
        isLoadingProvinsi = false;
      });
    } catch (e) {
      setState(() {
        isLoadingProvinsi = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> onProvinsiChanged(String provinsi) async {
    try {
      setState(() {
        selectedProvinsi = provinsi;
        selectedKabKota = null;
        kabKotaList = [];
        prayerData = null;
        todayPrayer = null;
        isLoadingKabKota = true;
        errorMessage = null;
      });

      kabKotaList = await _prayerService.getKabKota(provinsi);

      setState(() {
        isLoadingKabKota = false;
      });
    } catch (e) {
      setState(() {
        isLoadingKabKota = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> onKabKotaChanged(String kabkota) async {
    try {
      setState(() {
        selectedKabKota = kabkota;
        prayerData = null;
        todayPrayer = null;
        isLoadingPrayer = true;
        errorMessage = null;
      });

      final now = DateTime.now();

      prayerData = await _prayerService.getJadwalSholat(
        provinsi: selectedProvinsi!,
        kabkota: selectedKabKota!,
        bulan: now.month,
        tahun: now.year,
      );

      _setTodayPrayer();

      setState(() {
        isLoadingPrayer = false;
      });
    } catch (e) {
      setState(() {
        isLoadingPrayer = false;
        errorMessage = e.toString();
      });
    }
  }

  void _setTodayPrayer() {
    if (prayerData == null) return;

    final jadwalList = prayerData!['jadwal'] as List<dynamic>;
    final now = DateTime.now();

    todayPrayer = jadwalList.cast<Map<String, dynamic>>().firstWhere(
          (item) => item['tanggal'] == now.day,
      orElse: () => jadwalList.first as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> _getNextPrayer(List<Map<String, dynamic>> prayers) {
    final now = TimeOfDay.now();

    for (final prayer in prayers) {
      final time = prayer['time'] as String;
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      if (hour > now.hour || (hour == now.hour && minute > now.minute)) {
        return prayer;
      }
    }

    return prayers.first;
  }

  String _formatTime12Hour(String time24) {
    final parts = time24.split(':');
    int hour = int.parse(parts[0]);
    final int minute = int.parse(parts[1]);

    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;

    final minuteStr = minute.toString().padLeft(2, '0');
    return '$hour:$minuteStr $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      bottomNavigationBar: CustomBottomNavbar(
        currentIndex: 3,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CalculatorPage()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const PortfolioPage()),
            );
          }
        },
      ),
      body: SafeArea(
        child: errorMessage != null
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              errorMessage!,
              textAlign: TextAlign.center,
            ),
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 18),
              _buildHeroSection(),
              const SizedBox(height: 14),
              _buildLocationRow(),
              const SizedBox(height: 16),
              if (isLoadingPrayer)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (!isLoadingPrayer && todayPrayer != null)
                ..._buildPrayerList(),
              if (!isLoadingPrayer &&
                  selectedProvinsi != null &&
                  selectedKabKota == null)
                _buildInfoCard(
                  'Silakan pilih kabupaten / kota untuk menampilkan jadwal sholat.',
                ),
              if (!isLoadingPrayer &&
                  selectedProvinsi == null &&
                  selectedKabKota == null)
                _buildInfoCard(
                  'Pilih provinsi dan kabupaten / kota terlebih dahulu.',
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.menu, color: Color(0xff0F766E), size: 22),
            SizedBox(width: 10),
            Text(
              'Prayer Times',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        CircleAvatar(
          radius: 18,
          backgroundColor: Color(0xff1F2937),
          child: Icon(Icons.person, color: Colors.white, size: 18),
        ),
      ],
    );
  }

  Widget _buildHeroSection() {
    String nextPrayerName = 'Not Selected';
    String nextPrayerTime = '--:--';
    String location = 'Choose your city';
    String dateText = 'Select province and city first';

    if (todayPrayer != null && prayerData != null) {
      final prayers = [
        {'name': 'Fajr', 'time': todayPrayer!['subuh']},
        {'name': 'Sunrise', 'time': todayPrayer!['terbit']},
        {'name': 'Dhuhr', 'time': todayPrayer!['dzuhur']},
        {'name': 'Asr', 'time': todayPrayer!['ashar']},
        {'name': 'Maghrib', 'time': todayPrayer!['maghrib']},
        {'name': 'Isha', 'time': todayPrayer!['isya']},
      ];

      final nextPrayer = _getNextPrayer(prayers.cast<Map<String, dynamic>>());

      nextPrayerName = nextPrayer['name'];
      nextPrayerTime = _formatTime12Hour(nextPrayer['time']);
      location = prayerData!['kabkota'];
      dateText = '${todayPrayer!['hari']}, ${todayPrayer!['tanggal_lengkap']}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xff0F766E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NEXT PRAYER: ${nextPrayerName.toUpperCase()}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            nextPrayerTime,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Today prayer schedule',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        dateText,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRow() {
    return Row(
      children: [
        Expanded(
          child: _buildSmallDropdown(
            label: 'Provinsi',
            value: selectedProvinsi,
            items: provinsiList.map((item) => item.toString()).toList(),
            enabled: !isLoadingProvinsi,
            onChanged: (value) {
              if (value != null) {
                onProvinsiChanged(value);
              }
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildSmallDropdown(
            label: 'Kota',
            value: selectedKabKota,
            items: kabKotaList.map((item) => item.toString()).toList(),
            enabled: selectedProvinsi != null && !isLoadingKabKota,
            onChanged: (value) {
              if (value != null) {
                onKabKotaChanged(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSmallDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required bool enabled,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        onChanged: enabled ? onChanged : null,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          isDense: true,
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xff1F2937),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<Widget> _buildPrayerList() {
    final prayers = [
      {
        'name': 'Fajr',
        'time': todayPrayer!['subuh'],
        'icon': Icons.wb_twilight_outlined,
      },
      {
        'name': 'Sunrise',
        'time': todayPrayer!['terbit'],
        'icon': Icons.wb_sunny_outlined,
      },
      {
        'name': 'Dhuhr',
        'time': todayPrayer!['dzuhur'],
        'icon': Icons.light_mode_outlined,
      },
      {
        'name': 'Asr',
        'time': todayPrayer!['ashar'],
        'icon': Icons.sunny,
      },
      {
        'name': 'Maghrib',
        'time': todayPrayer!['maghrib'],
        'icon': Icons.nightlight_round,
      },
      {
        'name': 'Isha',
        'time': todayPrayer!['isya'],
        'icon': Icons.bedtime_outlined,
      },
    ];

    final nextPrayer = _getNextPrayer(prayers.cast<Map<String, dynamic>>());

    return prayers.map((prayer) {
      final isNext = prayer['name'] == nextPrayer['name'];

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: _buildPrayerCard(
          name: prayer['name'] as String,
          time: prayer['time'] as String,
          icon: prayer['icon'] as IconData,
          isHighlighted: isNext,
        ),
      );
    }).toList();
  }

  Widget _buildPrayerCard({
    required String name,
    required String time,
    required IconData icon,
    bool isHighlighted = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: isHighlighted
            ? Border.all(color: const Color(0xffBFE7E3), width: 1.4)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isHighlighted
                      ? const Color(0xff0F766E)
                      : const Color(0xffF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isHighlighted
                      ? Colors.white
                      : const Color(0xff0F766E),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff1F2937),
                      ),
                    ),
                    Text(
                      _formatTime12Hour(time),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Color(0xff4B5563),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 6,
            decoration: BoxDecoration(
              color: const Color(0xffE5E7EB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: isHighlighted ? 140 : 0,
                height: 6,
                decoration: BoxDecoration(
                  color: const Color(0xff0F766E),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          height: 1.6,
          color: Color(0xff475569),
        ),
      ),
    );
  }
}