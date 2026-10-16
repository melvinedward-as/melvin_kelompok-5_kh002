import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pencatatan Stok Barang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const StokBarangPage(),
    );
  }
}

class StokBarangPage extends StatefulWidget {
  const StokBarangPage({super.key});

  @override
  State<StokBarangPage> createState() => _StokBarangPageState();
}

class _StokBarangPageState extends State<StokBarangPage> {
  final _formKey = GlobalKey<FormState>();

  // 5 Controller untuk 5 TextFormField
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _tglMasukController = TextEditingController();
  final TextEditingController _tglKeluarController = TextEditingController();
  final TextEditingController _kodeController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();

  bool _isLoading = false;

  Future<void> _simpanBarang() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Ambil data dan konversi Kode Barang & Jumlah Stok menjadi int
      final String namaBarang = _namaController.text.trim();
      final String tglMasuk = _tglMasukController.text.trim();
      final String tglKeluar = _tglKeluarController.text.trim();
      final int kodeBarang = int.parse(_kodeController.text.trim());
      final int jumlahStok = int.parse(_stokController.text.trim());

      // Simpan ke Firestore dengan struktur yang diminta
      await FirebaseFirestore.instance.collection('stok_barang').add({
        'nama_barang': namaBarang,
        'tanggal_masuk': tglMasuk,
        'tanggal_keluar': tglKeluar,
        'kode_barang': kodeBarang,
        'jumlah_stok': jumlahStok,
        'waktu': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      // Notifikasi berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data barang berhasil disimpan!'),
          backgroundColor: Colors.green,
        ),
      );

      // Kosongkan kembali seluruh field input
      _namaController.clear();
      _tglMasukController.clear();
      _tglKeluarController.clear();
      _kodeController.clear();
      _stokController.clear();
      _formKey.currentState!.reset();
    } catch (e) {
      if (!mounted) return;

      // Pesan kesalahan jika gagal
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _tglMasukController.dispose();
    _tglKeluarController.dispose();
    _kodeController.dispose();
    _stokController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencatatan Stok Barang'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Nama Barang (Inisial Nama Depan: M / Melvin)
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Barang',
                  hintText: 'Contoh: Meja (Inisial M)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama Barang wajib diisi';
                  }
                  // Validasi opsional: pastikan berawalan huruf M (inisial nama depan Melvin)
                  if (!value.trim().toLowerCase().startsWith('m')) {
                    return 'Nama Barang harus berawalan huruf M (Inisial Nama Depan)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 2. Tanggal Masuk Barang
              TextFormField(
                controller: _tglMasukController,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Masuk Barang',
                  hintText: 'Contoh: 2026-06-01',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tanggal Masuk Barang wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. Tanggal Keluar Barang
              TextFormField(
                controller: _tglKeluarController,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Keluar Barang',
                  hintText: 'Contoh: 2026-06-10',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tanggal Keluar Barang wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 4. Kode Barang (Min 6 angka, 2 angka terakhir NIM = 24, NIM Genap -> Bilangan Bulat)
              TextFormField(
                controller: _kodeController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kode Barang',
                  hintText: 'Minimal 6 digit angka (NIM Genap: Bilangan Bulat)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Kode Barang wajib diisi';
                  }
                  final trimmed = value.trim();
                  // Validasi minimal 6 angka & berupa integer (karena NIM 24 genap)
                  if (int.tryParse(trimmed) == null) {
                    return 'Kode Barang harus berupa bilangan bulat (integer)';
                  }
                  if (trimmed.length < 6) {
                    return 'Kode Barang minimal harus 6 angka';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 5. Jumlah Stok (Angka bulat, tidak boleh negatif)
              TextFormField(
                controller: _stokController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Stok',
                  hintText: 'Masukkan jumlah stok (>= 0)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jumlah Stok wajib diisi';
                  }
                  final int? stok = int.tryParse(value.trim());
                  if (stok == null) {
                    return 'Jumlah Stok harus berupa bilangan bulat';
                  }
                  if (stok < 0) {
                    return 'Jumlah Stok tidak boleh negatif';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Tombol Simpan Barang
              ElevatedButton(
                onPressed: _isLoading ? null : _simpanBarang,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(_isLoading ? 'Menyimpan...' : 'Simpan Barang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
