import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:volume_controller/volume_controller.dart';
import 'package:kiosk_mode/kiosk_mode.dart';
import 'package:no_screenshot/no_screenshot.dart';

// GANTI dengan URL Firebase Realtime Database Anda (akhiri dengan /links.json)
const String firebaseUrl = 'https://exambrodeltas-default-rtdb.asia-southeast1.firebasedatabase.app/links.json';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const ExambroDeltasApp());
}

class ExambroDeltasApp extends StatelessWidget {
  const ExambroDeltasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exambro Deltas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A1931),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00A8FF),
          secondary: Color(0xFF1E3A5F),
        ),
      ),
      home: const HalamanUtama(),
    );
  }
}

// ==========================================
// GAMBAR 1: HALAMAN UTAMA & ATURAN UJIAN
// ==========================================
class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  final _noScreenshot = NoScreenshot.instance;

  @override
  void initState() {
    super.initState();
    _noScreenshot.screenshotOff();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1931), Color(0xFF13294B), Color(0xFF0A1931)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Logo Perisai
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00A8FF).withOpacity(0.15),
                    border: Border.all(color: const Color(0xFF00A8FF), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00A8FF).withOpacity(0.35),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.shield_rounded, size: 54, color: Color(0xFF00A8FF)),
                ),
                const SizedBox(height: 16),
                const Text(
                  'EXAMBRO DELTAS',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.8,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'SISTEM UJIAN SEKOLAH DIGITAL',
                  style: TextStyle(fontSize: 12, letterSpacing: 1.5, color: Colors.white70),
                ),
                const SizedBox(height: 28),

                // Kotak Petunjuk Aturan
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF162C4E).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline, color: Color(0xFF00A8FF), size: 20),
                              SizedBox(width: 8),
                              Text(
                                'PETUNJUK PELAKSANAAN UJIAN',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF00A8FF),
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white24, height: 24),
                          _itemAturan('1', 'Gunakan jaringan internet yang stabil selama ujian berlangsung.'),
                          _itemAturan('2', 'Pastikan daya baterai mencukupi untuk menyelesaikan ujian.'),
                          _itemAturan('3', 'Dilarang keluar dari aplikasi atau membuka aplikasi lain saat ujian aktif.'),
                          _itemAturan('4', 'Dilarang melakukan tangkapan layar (screenshot) atau merekam layar.'),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol Masuk Ruang Ujian
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HalamanPilihKelas()),
                      );
                    },
                    icon: const Icon(Icons.login_rounded, color: Colors.white),
                    label: const Text(
                      'MASUK RUANG UJIAN',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A8FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Tombol Tutup Aplikasi
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => SystemNavigator.pop(),
                    icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
                    label: const Text(
                      'TUTUP APLIKASI',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _itemAturan(String nomor, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: const Color(0xFF00A8FF),
            child: Text(nomor, style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(teks, style: const TextStyle(fontSize: 14, color: Colors.white, height: 1.4)),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GAMBAR 2: HALAMAN PILIH KELAS (X, XI, XII)
// ==========================================
class HalamanPilihKelas extends StatefulWidget {
  const HalamanPilihKelas({super.key});

  @override
  State<HalamanPilihKelas> createState() => _HalamanPilihKelasState();
}

class _HalamanPilihKelasState extends State<HalamanPilihKelas> {
  // Link default cadangan jika Firebase belum diisi
  Map<String, String> _links = {
    'X': 'https://sites.google.com/view/link-kelas-x',
    'XI': 'https://sites.google.com/view/link-kelas-xi',
    'XII': 'https://sites.google.com/view/link-kelas-xii',
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ambilLinkDariWeb();
  }

  Future<void> _ambilLinkDariWeb() async {
    setState(() => _loading = true);
    try {
      final response = await http.get(Uri.parse(firebaseUrl)).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200 && response.body != 'null') {
        final data = json.decode(response.body);
        setState(() {
          if (data['kelas_x'] != null && data['kelas_x'].toString().isNotEmpty) _links['X'] = data['kelas_x'];
          if (data['kelas_xi'] != null && data['kelas_xi'].toString().isNotEmpty) _links['XI'] = data['kelas_xi'];
          if (data['kelas_xii'] != null && data['kelas_xii'].toString().isNotEmpty) _links['XII'] = data['kelas_xii'];
        });
      }
    } catch (_) {
      // Tetap gunakan link cadangan jika offline / URL belum diset
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _bukaUjian(String kelas) {
    final url = _links[kelas] ?? '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanUjianWebView(kelas: kelas, url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1931),
        elevation: 0,
        title: const Text('PILIH KELAS UJIAN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sinkronkan Link',
            onPressed: _ambilLinkDariWeb,
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A1931), Color(0xFF13294B)],
          ),
        ),
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF00A8FF)))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Silakan pilih jenjang kelas Anda untuk memulai ujian:',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 30),
                  _tombolKelas('KELAS X', 'Ujian Tingkat Kelas 10', Icons.looks_one_rounded, () => _bukaUjian('X')),
                  const SizedBox(height: 18),
                  _tombolKelas('KELAS XI', 'Ujian Tingkat Kelas 11', Icons.looks_two_rounded, () => _bukaUjian('XI')),
                  const SizedBox(height: 18),
                  _tombolKelas('KELAS XII', 'Ujian Tingkat Kelas 12', Icons.looks_3_rounded, () => _bukaUjian('XII')),
                ],
              ),
      ),
    );
  }

  Widget _tombolKelas(String judul, String subjudul, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF16325B), Color(0xFF1E4885)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF00A8FF).withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFF00A8FF).withOpacity(0.2),
              child: Icon(icon, color: const Color(0xFF00A8FF), size: 30),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(subjudul, style: const TextStyle(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF00A8FF)),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// GAMBAR 3: HALAMAN UJIAN WEBVIEW + TOP BAR + BOTTOM NAV + VOICE
// ==========================================
class HalamanUjianWebView extends StatefulWidget {
  final String kelas;
  final String url;

  const HalamanUjianWebView({super.key, required this.kelas, required this.url});

  @override
  State<HalamanUjianWebView> createState() => _HalamanUjianWebViewState();
}

class _HalamanUjianWebViewState extends State<HalamanUjianWebView> {
  late final WebViewController _controller;
  final Battery _battery = Battery();
  final FlutterTts _tts = FlutterTts();

  int _batteryLevel = 100;
  bool _isOnline = true;
  String _jamSekarang = '';
  bool _isLoadingPage = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    startKioskMode();
    _initWebView();
    _initStatusBar();
    _initTts();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoadingPage = true),
          onPageFinished: (_) => setState(() => _isLoadingPage = false),
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _initStatusBar() {
    _updateInfo();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _updateInfo());
  }

  Future<void> _updateInfo() async {
    final level = await _battery.batteryLevel;
    final conn = await Connectivity().checkConnectivity();
    final now = DateTime.now();
    final jam = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    if (mounted) {
      setState(() {
        _batteryLevel = level;
        _isOnline = !conn.contains(ConnectivityResult.none);
        _jamSekarang = jam;
      });
    }
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('id-ID');
    await _tts.setSpeechRate(0.48);
    // Pitch lebih rendah (0.72) agar terdengar seperti suara cowok yang tegas
    await _tts.setPitch(0.72);
  }

  Future<void> _keluarDenganSuara() async {
    // Set volume HP ke 95%
    VolumeController().setVolume(0.95, showSystemUI: false);

    // Putar suara cowok
    await _tts.speak('Anda keluar dari exambrowser deltas');

    // Tunggu suara selesai sebelum keluar dari halaman ujian
    await Future.delayed(const Duration(seconds: 3));
    await stopKioskMode();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1931),
        body: SafeArea(
          child: Column(
            children: [
              // TOP BAR: Tulisan EXAM + Indikator Wi-Fi, Baterai, Jam
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                color: const Color(0xFF0A1931),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield, color: Color(0xFF00A8FF), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'EXAM • KELAS ${widget.kelas}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            letterSpacing: 1.2,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          _isOnline ? Icons.wifi : Icons.wifi_off,
                          color: _isOnline ? Colors.greenAccent : Colors.redAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          _batteryLevel > 20 ? Icons.battery_std : Icons.battery_alert,
                          color: _batteryLevel > 20 ? Colors.white : Colors.redAccent,
                          size: 18,
                        ),
                        Text('$_batteryLevel%', style: const TextStyle(fontSize: 12, color: Colors.white)),
                        const SizedBox(width: 10),
                        Text(
                          _jamSekarang,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF00A8FF)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (_isLoadingPage)
                const LinearProgressIndicator(color: Color(0xFF00A8FF), backgroundColor: Color(0xFF162C4E)),

              // AREA FULL SOAL (GOOGLE SITE / GOOGLE FORM)
              Expanded(
                child: WebViewWidget(controller: _controller),
              ),

              // BOTTOM BAR: Kembali, Lanjut, Muat Ulang, Keluar
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFF0A1931),
                  border: Border(top: BorderSide(color: Colors.white24)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _tombolNav(Icons.arrow_back_ios_new_rounded, 'Kembali', Colors.white, () async {
                      if (await _controller.canGoBack()) _controller.goBack();
                    }),
                    _tombolNav(Icons.arrow_forward_ios_rounded, 'Lanjut', Colors.white, () async {
                      if (await _controller.canGoForward()) _controller.goForward();
                    }),
                    _tombolNav(Icons.refresh_rounded, 'Muat Ulang', const Color(0xFF00A8FF), () {
                      _controller.reload();
                    }),
                    _tombolNav(Icons.exit_to_app_rounded, 'Keluar', Colors.redAccent, _keluarDenganSuara),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombolNav(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
