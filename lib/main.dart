import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:image_picker/image_picker.dart';


/* Plugin untuk menampilkan
notifikasi lokal pada perangkat. Diinisialisasi sekali di
level global agar bisa diakses dari mana saja. */
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Ambil daftar kamera yang tersedia
  cameras = await availableCameras();

  // Inisialisasi notifikasi lokal
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(settings: initSettings);

  runApp(const MyApp());
}

/* MyApp (MaterialApp) - Widget root aplikasi yang mengatur
tema dan halaman utama. MaterialApp menyediakan navigasi,
theming, dan lokalisasi untuk seluruh aplikasi.*/
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ambil Foto & Notifikasi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 243, 115, 4)),
        useMaterial3: true,
      ),
      home: const PhotoPage(),
    );
  }
}

/*
 PhotoPage (StatefulWidget) - Halaman utama yang menampilkan
 2 tombol (Kamera & Galeri) dan preview foto yang diambil.
 Menggunakan StatefulWidget karena state gambar berubah
 setiap kali user mengambil/memilih foto.
 */
class PhotoPage extends StatefulWidget {
  const PhotoPage({super.key});

  @override
  State<PhotoPage> createState() => _PhotoPageState();
}

class _PhotoPageState extends State<PhotoPage> {
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  /// Membuka kamera langsung menggunakan Camera API
  /// Navigasi ke CameraScreen dan menunggu hasil foto
  Future<void> _openCamera() async {
    final String? imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const CameraScreen()),
    );

    if (imagePath != null) {
      setState(() {
        _imageFile = File(imagePath);
      });
      await _showNotification(
        'Foto dari Kamera',
        'Foto berhasil diambil menggunakan Camera API!',
      );
    }
  }

  /// Memilih foto dari galeri menggunakan image_picker
  Future<void> _pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
      await _showNotification(
        'Foto dari Galeri',
        'Foto berhasil dipilih dari galeri!',
      );
    }
  }

  /// Menampilkan notifikasi lokal
  Future<void> _showNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'photo_channel',
          'Photo Notifications',
          channelDescription:
              'Notifikasi saat foto berhasil diambil atau dipilih',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     
      appBar: AppBar(
        title: const Text('Ambil Foto & Notifikasi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
           
            ElevatedButton.icon(
              onPressed: _openCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Buka Kamera (Camera API)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 16),

           
            /* ElevatedButton (Pilih dari Galeri) - Tombol untuk membuka
             galeri foto perangkat menggunakan image_picker dengan
             source ImageSource.gallery. */
           
            ElevatedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Pilih dari Galeri (image_picker)'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),

            const SizedBox(height: 32),

            /* Container (Preview Foto) - Area untuk menampilkan preview
             foto yang telah diambil/dipilih. Jika belum ada foto,
             menampilkan placeholder icon dan teks instruksi. */
            Container(
              height: 400,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[400]!),
              ),
              child: _imageFile != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(
                        _imageFile!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada foto.\nAmbil dari kamera atau pilih dari galeri.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}


/* CameraScreen (StatefulWidget) - Halaman kamera custom yang
 menggunakan Camera API (package:camera) secara langsung.
 Menampilkan live preview dari kamera dan tombol shutter
 untuk mengambil foto. Hasil foto dikembalikan ke halaman
 sebelumnya melalui Navigator.pop. */
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isTakingPicture = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  /// Inisialisasi CameraController dengan kamera belakang
  Future<void> _initializeCamera() async {
    if (cameras.isEmpty) {
      return;
    }

    // Gunakan kamera belakang (index 0 biasanya kamera belakang)
    final CameraDescription camera = cameras.first;

    _controller = CameraController(camera, ResolutionPreset.high);

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Error inisialisasi kamera: $e');
    }
  }

  /// Mengambil foto menggunakan CameraController.takePicture()
  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isTakingPicture) return;

    setState(() {
      _isTakingPicture = true;
    });

    try {
      final XFile photo = await _controller!.takePicture();
      if (mounted) {
        Navigator.pop(context, photo.path);
      }
    } catch (e) {
      debugPrint('Error mengambil foto: $e');
      setState(() {
        _isTakingPicture = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Kamera'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isInitialized
          ? Column(
              children: [
              /*CameraPreview - Menampilkan live preview dari kamera
                menggunakan CameraController. Widget ini menampilkan
                apa yang dilihat kamera secara real-time.*/
               
                Expanded(
                  child: Center(child: CameraPreview(_controller!)),
                ),

             
                
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: IconButton.filled(
                    onPressed: _isTakingPicture ? null : _takePicture,
                    iconSize: 36,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      fixedSize: const Size(72, 72),
                      side: const BorderSide(color: Colors.grey, width: 4),
                    ),
                    icon: _isTakingPicture
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : const Icon(
                            Icons.camera,
                            color: Colors.black,
                          ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Memuat kamera...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
    );
  }
}
