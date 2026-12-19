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
const String firebaseUrl = 'https://PROJECT-ANDA-default-rtdb.asia-southeast1.firebasedatabase.app/links.json';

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
      title: 'Exambro_Deltas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HalamanUtama(),
    );
  }
}

// ==========================================
// GAMBAR 1: HALAMAN UTAMA (SESUAI hal1.png)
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background persis dari gambar Canva hal1.png
          Image.asset(
            'assets/hal1.png',
            fit: BoxFit.cover,
          ),
          // Area klik transparan tepat di atas tombol "Masuk ruang ujian" & "Tutup Aplikasi"
          LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              final w = constraints.maxWidth;
              return Stack(
                children: [
                  // Tombol Masuk ruang ujian
                  Positioned(
                    top: h * 0.70,
                    left: w * 0.10,
                    right: w * 0.10,
                    height: h * 0.075,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HalamanPilihKelas()),
                        );
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
                  // Tombol Tutup Aplikasi
                  Positioned(
                    top: h * 0.79,
                    left: w * 0.10,
                    right: w * 0.10,
                    height: h * 0.075,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => SystemNavigator.pop(),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GAMBAR 2: HALAMAN PILIH KELAS (SESUAI hal2.png)
// ==========================================
class HalamanPilihKelas extends StatefulWidget {
  const HalamanPilihKelas({super.key});

  @override
  State<HalamanPilihKelas> createState() => _HalamanPilihKelasState();
}

class _HalamanPilihKelasState extends State<HalamanPilihKelas> {
  Map<String, String> _links = {
    'X': 'https://sites.google.com/view/link-kelas-x',
    'XI': 'https://sites.google.com/view/link-kelas-xi',
    'XII': 'https://sites.google.com/view/link-kelas-xii',
  };
  bool _loading = false;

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
      // Gunakan link cadangan jika offline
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background persis dari gambar Canva hal2.png
          Image.asset(
            'assets/hal2.png',
            fit: BoxFit.cover,
          ),
          // Area klik transparan tepat di atas tombol KELAS X, XI, XII
          LayoutBuilder(
            builder: (context, constraints) {
              final h = constraints.maxHeight;
              final w = constraints.maxWidth;
              return Stack(
                children: [
                  // KELAS X
                  Positioned(
                    top: h * 0.53,
                    left: w * 0.11,
                    right: w * 0.11,
                    height: h * 0.075,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _bukaUjian('X'),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  // KELAS XI
                  Positioned(
                    top: h * 0.635,
                    left: w * 0.11,
                    right: w * 0.11,
                    height: h * 0.075,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _bukaUjian('XI'),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  // KELAS XII
                  Positioned(
                    top: h * 0.735,
                    left: w * 0.11,
                    right: w * 0.11,
                    height: h * 0.075,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _bukaUjian('XII'),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              );
            },
          ),
          // Tombol sinkronisasi kecil di pojok kanan atas
          Positioned(
            top: 32,
            right: 12,
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : IconButton(
                    icon: const Icon(Icons.sync, color: Color(0xFF1F3B82)),
                    tooltip: 'Sinkronkan Link',
                    onPressed: _ambilLinkDariWeb,
                  ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GAMBAR 3: HALAMAN UJIAN (SESUAI hal3.png)
// ==========================================
class HalamanUjianWebView extends StatefulWidget {
  final String kelas;
  final String url;

  const HalamanUjianWebView({super.key, required this.kelas, required this.url});

  @override
  State<HalamanUjianWebView> createState() => _HalamanUjianWebViewState();
}

class _HalamanUjianWebViewState extends State<HalamanUjianWebView> {
  static const Color _barColor = Color(0xFF3B7A62); // Hijau tua sesuai hal3.png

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
    await _tts.setPitch(0.72); // Suara cowok
  }

  Future<void> _keluarDenganSuara() async {
    VolumeController().setVolume(0.95, showSystemUI: false);
    await _tts.speak('Anda keluar dari exambrowser deltas');
    await Future.delayed(const Duration(seconds: 3));
    await stopKioskMode();
    if (mounted) Navigator.pop(context);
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
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // TOP BAR HIJAU SESUAI hal3.png
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: _barColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exambro_Deltas',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Secure Examination Browser',
                          style: TextStyle(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(
                          _isOnline ? Icons.wifi : Icons.wifi_off,
                          color: _isOnline ? Colors.black : Colors.redAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _batteryLevel > 20 ? Icons.battery_charging_full : Icons.battery_alert,
                          color: Colors.black,
                          size: 22,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _jamSekarang,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (_isLoadingPage)
                const LinearProgressIndicator(color: _barColor, backgroundColor: Colors.black12),

              // AREA FULL SOAL G-FORM
              Expanded(
                child: WebViewWidget(controller: _controller),
              ),

              // BOTTOM BAR HIJAU SESUAI hal3.png
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                color: _barColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _tombolNav(Icons.arrow_back, 'KEMBALI', Colors.white, () async {
                      if (await _controller.canGoBack()) _controller.goBack();
                    }),
                    _tombolNav(Icons.refresh, 'MUAT ULANG', Colors.white, () {
                      _controller.reload();
                    }),
                    _tombolNav(Icons.arrow_forward, 'LANJUT', Colors.white, () async {
                      if (await _controller.canGoForward()) _controller.goForward();
                    }),
                    _tombolNav(Icons.logout, 'KELUAR', const Color(0xFFFF1A1A), _keluarDenganSuara),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
