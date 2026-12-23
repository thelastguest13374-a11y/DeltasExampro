import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:audioplayers/audioplayers.dart';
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
      title: 'Exambro_Deltas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HalamanUtama(),
    );
  }
}

// ==========================================
// GAMBAR 1: HALAMAN UTAMA (hal1.png)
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
          Image.asset(
            'assets/hal1.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 54),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Tombol Masuk ruang ujian
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HalamanPilihKelas()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A7A43),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 6,
                      ),
                      child: const Text(
                        'Masuk ruang ujian',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tombol Tutup Aplikasi
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => SystemNavigator.pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFCC0000),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 6,
                      ),
                      child: const Text(
                        'Tutup Aplikasi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 56), // Ruang untuk teks footer Canva
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// GAMBAR 2: HALAMAN PILIH KELAS (hal2.png)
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
          Image.asset(
            'assets/hal2.png',
            fit: BoxFit.cover,
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 45),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
              _tombolKelas('E - ASESMEN 1', const Color(0xFFCC0000), () => _bukaUjian('X')),
              const SizedBox(height: 18),
              _tombolKelas('E - ASESMEN 2', const Color(0xFFC9A200), () => _bukaUjian('XI')),
              const SizedBox(height: 18),
              _tombolKelas('E - ASESMEN 3', const Color(0xFF0A7A43), () => _bukaUjian('XII')),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                label: const Text(
                  'KEMBALI',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white70, width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              const SizedBox(height: 99), // Ruang untuk teks footer Canva
                ],
              ),
            ),
          ),
          // Tombol sinkronisasi di pojok kanan atas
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

  Widget _tombolKelas(String label, Color warna, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: warna,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 6,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ==========================================
// GAMBAR 3: HALAMAN UJIAN WEBVIEW (hal3.png)
// ==========================================
class HalamanUjianWebView extends StatefulWidget {
  final String kelas;
  final String url;

  const HalamanUjianWebView({super.key, required this.kelas, required this.url});

  @override
  State<HalamanUjianWebView> createState() => _HalamanUjianWebViewState();
}

class _HalamanUjianWebViewState extends State<HalamanUjianWebView> {
  static const Color _barColor = Color(0xFF3B7A62);

  late final WebViewController _controller;
  final Battery _battery = Battery();
  final AudioPlayer _audioPlayer = AudioPlayer();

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

  Future<void> _keluarDenganSuara() async {
    // Set volume HP ke 95%
    VolumeController().setVolume(0.95, showSystemUI: false);

    // Putar file rekaman voice_Andrie.mp3
    await _audioPlayer.play(AssetSource('voice_Andrie.mp3'));

    // Tunggu suara selesai sebelum keluar dari ruang ujian
    await Future.delayed(const Duration(seconds: 3));
    await stopKioskMode();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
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
              // TOP BAR HIJAU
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
                          'Created by : Andri Kurniawan',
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

              // BOTTOM BAR HIJAU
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
