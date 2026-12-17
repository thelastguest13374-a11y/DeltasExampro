import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:kiosk_mode/kiosk_mode.dart';
import 'package:no_screenshot/no_screenshot.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Notifikasi Lokal
  const AndroidInitializationSettings initAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  await flutterLocalNotificationsPlugin.initialize(
    const InitializationSettings(android: initAndroid),
  );

  // Blokir Screenshot & Screen Record
  await NoScreenshot.instance.screenshotOff();

  runApp(const ExambroApp());
}

class ExambroApp extends StatelessWidget {
  const ExambroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exambro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6F9FA),
        primaryColor: const Color(0xFF428A96),
        fontFamily: 'Roboto',
      ),
      home: const PengaturanServerPage(),
    );
  }
}

// ==========================================================
// HALAMAN 1: PENGATURAN SERVER (Sesuai Gambar 1)
// ==========================================================
class PengaturanServerPage extends StatefulWidget {
  const PengaturanServerPage({super.key});

  @override
  State<PengaturanServerPage> createState() => _PengaturanServerPageState();
}

class _PengaturanServerPageState extends State<PengaturanServerPage> {
  final TextEditingController _urlController = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController();

  void _lanjutKePenyematan() {
    String url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan alamat server terlebih dahulu!')),
      );
      return;
    }
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WajibSematkanPage(urlServer: url),
      ),
    );
  }

  Future<void> _scanDariGaleri() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final BarcodeCapture? capture = await _scannerController.analyzeImage(image.path);
    if (capture != null && capture.barcodes.isNotEmpty) {
      final String? code = capture.barcodes.first.rawValue;
      if (code != null && mounted) {
        setState(() => _urlController.text = code);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('QR Berhasil dibaca: $code')),
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR Code tidak ditemukan pada gambar!')),
      );
    }
  }

  void _bukaKameraQR() async {
    final hasilScan = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScanQRPage()),
    );
    if (hasilScan != null && mounted) {
      setState(() => _urlController.text = hasilScan);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pengaturan Server',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2D36),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Hubungkan Exambro dengan server ujian Anda.',
                style: TextStyle(fontSize: 15, color: Color(0xFF6B7C87)),
              ),
              const SizedBox(height: 28),

              // KARTU UTAMA
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Alamat Server',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2D36),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.language, color: Color(0xFF428A96)),
                        hintText: 'contoh: domain.com/ujian',
                        filled: true,
                        fillColor: const Color(0xFFF3F6F8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _lanjutKePenyematan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF428A96),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'LANJUTKAN',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade200)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'ATAU PILIH METODE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8C9AA3),
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade200)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tombol Scan QR Code
                    _buildMetodeTile(
                      icon: Icons.qr_code_scanner,
                      title: 'Scan QR Code',
                      subtitle: 'Pindai QR Code alamat server',
                      onTap: _bukaKameraQR,
                    ),
                    const SizedBox(height: 12),

                    // Tombol Pilih dari Galeri
                    _buildMetodeTile(
                      icon: Icons.image_outlined,
                      title: 'Pilih dari Galeri',
                      subtitle: 'Gunakan gambar QR Code',
                      onTap: _scanDariGaleri,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // KOTAK PETUNJUK PENGGUNAAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3F5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 18, color: Color(0xFF428A96)),
                        SizedBox(width: 8),
                        Text(
                          'Petunjuk Penggunaan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF428A96),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      '1. Pastikan alamat server benar dan dapat diakses.\n'
                      '2. Hindari penggunaan URL shortener.\n'
                      '3. Gunakan QR Code dengan format URL yang sesuai.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF4A5D68),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetodeTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8EC)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF428A96)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2D36),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF7B8C96)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF8C9AA3)),
          ],
        ),
      ),
    );
  }
}

// HALAMAN PEMINDAI QR KAMERA
class ScanQRPage extends StatelessWidget {
  const ScanQRPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code Server'),
        backgroundColor: const Color(0xFF428A96),
        foregroundColor: Colors.white,
      ),
      body: MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
            Navigator.pop(context, barcodes.first.rawValue);
          }
        },
      ),
    );
  }
}

// ==========================================================
// HALAMAN 2: APLIKASI WAJIB DISEMATKAN (Sesuai Gambar 2)
// ==========================================================
class WajibSematkanPage extends StatelessWidget {
  final String urlServer;
  const WajibSematkanPage({super.key, required this.urlServer});

  Future<void> _aktifkanDanMasuk(BuildContext context) async {
    // 1. Aktifkan Full Screen Immersive
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // 2. Memanggil Pop-up Sistem Sematkan Layar (Screen Pinning)
    try {
      await startKioskMode();
    } catch (_) {}

    if (context.mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => UjianWebViewPage(urlServer: urlServer),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ikon Perisai Gembok
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: Color(0xFFE7F3F5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security,
                  size: 48,
                  color: Color(0xFF428A96),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Aplikasi Wajib Disematkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2D36),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Aktifkan penyematan layar untuk menjaga aplikasi ujian tetap berada di depan dan mencegah perpindahan aplikasi.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.4, color: Color(0xFF6B7C87)),
              ),
              const SizedBox(height: 28),

              // KARTU CARA MENGAKTIFKAN
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Cara Mengaktifkan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2D36),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildStep(
                      icon: Icons.push_pin,
                      title: '01. Sematkan Aplikasi',
                      desc: 'Aktifkan fitur penyematan layar Android dengan cara klik tombol izinkan dan lanjutkan.',
                    ),
                    const Divider(height: 28, color: Color(0xFFECF1F4)),
                    _buildStep(
                      icon: Icons.smartphone,
                      title: '02. Konfirmasi Sistem',
                      desc: 'Ikuti konfirmasi penyematan yang muncul pada perangkat.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // TOMBOL IZINKAN DAN LANJUTKAN
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => _aktifkanDanMasuk(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF428A96),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'IZINKAN DAN LANJUTKAN',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tampilan konfirmasi dapat berbeda tergantung versi Android dan pengaturan perangkat.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Color(0xFF8C9AA3)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required IconData icon,
    required String title,
    required String desc,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF428A96), size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2D36),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF6B7C87)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==========================================================
// HALAMAN 3: WEBVIEW UJIAN + DETEKSI & NOTIF KELUAR APLIKASI
// ==========================================================
class UjianWebViewPage extends StatefulWidget {
  final String urlServer;
  const UjianWebViewPage({super.key, required this.urlServer});

  @override
  State<UjianWebViewPage> createState() => _UjianWebViewPageState();
}

class _UjianWebViewPageState extends State<UjianWebViewPage> with WidgetsBindingObserver {
  late final WebViewController _webController;
  int _jumlahPelanggaran = 0;

  // PIN Pengawas untuk mengakhiri ujian
  final String _pinPengawas = "123456";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.urlServer));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // DETEKSI SAAT SISWA KELUAR APLIKASI (HOME / RECENT APPS / NOTIFIKASI)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _jumlahPelanggaran++;
      _kirimNotifikasiPeringatan();
    } else if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      _tampilkanDialogPelanggaran();
    }
  }

  Future<void> _kirimNotifikasiPeringatan() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'exam_alert_channel',
      'Peringatan Ujian',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );
    await flutterLocalNotificationsPlugin.show(
      0,
      'PERINGATAN UJIAN!',
      'Anda terdeteksi keluar dari aplikasi ujian (Pelanggaran ke-$_jumlahPelanggaran).',
      const NotificationDetails(android: androidDetails),
    );
  }

  void _tampilkanDialogPelanggaran() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Terdeteksi Keluar Aplikasi!', style: TextStyle(color: Colors.red)),
        content: Text(
          'Sistem mencatat Anda telah meninggalkan layar ujian sebanyak $_jumlahPelanggaran kali.\n\n'
          'Segera lanjutkan ujian atau hubungi pengawas.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF428A96)),
            child: const Text('Kembali ke Ujian', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  void _dialogKeluarPengawas() {
    final TextEditingController pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Akhiri Ujian'),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Masukkan PIN Pengawas'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (pinCtrl.text == _pinPengawas) {
                await stopKioskMode();
                SystemNavigator.pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN Pengawas Salah!')),
                );
              }
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Blokir tombol Back
      onPopInvokedWithResult: (didPop, result) async {
        if (await _webController.canGoBack()) {
          _webController.goBack();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gunakan ikon gembok di kanan atas untuk keluar ujian!')),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            WebViewWidget(controller: _webController),
            // Tombol Gembok Tersembunyi untuk Pengawas
            Positioned(
              top: 24,
              right: 10,
              child: FloatingActionButton.small(
                backgroundColor: Colors.black.withOpacity(0.4),
                onPressed: _dialogKeluarPengawas,
                child: const Icon(Icons.lock, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
