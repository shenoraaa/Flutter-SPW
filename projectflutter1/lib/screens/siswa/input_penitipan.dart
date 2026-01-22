import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class InputPenitipanPage extends StatefulWidget {
  const InputPenitipanPage({super.key});

  @override
  State<InputPenitipanPage> createState() => _InputPenitipanPageState();
}

class _InputPenitipanPageState extends State<InputPenitipanPage> {
  final namaController = TextEditingController();
  final kelasController = TextEditingController();
  final produkController = TextEditingController();
  final jumlahController = TextEditingController();
  final hargaController = TextEditingController();

  final String tanggal = DateFormat('yyyy-MM-dd').format(DateTime.now());

  final ImagePicker _picker = ImagePicker();
  File? pickedImage;
  Uint8List? webImage;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      namaController.text = prefs.getString('username') ?? '';
      kelasController.text = prefs.getString('kelas') ?? '';
    });
  }

  Future<void> pilihGambar() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image != null) {
      if (kIsWeb) {
        webImage = await image.readAsBytes();
      } else {
        pickedImage = File(image.path);
      }
      setState(() {});
    }
  }

  Future<void> simpanPenitipan() async {
    if (produkController.text.isEmpty ||
        jumlahController.text.isEmpty ||
        hargaController.text.isEmpty) {
      _snack("Lengkapi semua data", Colors.redAccent);
      return;
    }

    setState(() => loading = true);

    final uri = Uri.parse("http://10.113.3.185/api_spw/tambah_penitipan.php");
    final request = http.MultipartRequest('POST', uri);

    request.fields.addAll({
      'nama_penitip': namaController.text,
      'kelas': kelasController.text,
      'nama_produk': produkController.text,
      'jumlah': jumlahController.text,
      'harga': hargaController.text,
      'tanggal': tanggal,
    });

    if (kIsWeb && webImage != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          webImage!,
          filename: 'gambar.png',
        ),
      );
    } else if (pickedImage != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', pickedImage!.path),
      );
    }

    final response = await request.send();

    if (!mounted) return;

    setState(() => loading = false);

    if (response.statusCode == 200) {
      _snack("Penitipan berhasil disimpan 🎉", Colors.green);
      Navigator.pop(context);
    } else {
      _snack("Gagal menyimpan data", Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Input Penitipan"),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3F51B5), Color(0xFF2196F3)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2, color: Colors.white, size: 34),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Titip Produk",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "Isi data produk penitipan",
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// FORM CARD
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _input(
                    namaController,
                    "Nama Penitip",
                    icon: Icons.person,
                    enabled: false,
                  ),
                  _input(
                    kelasController,
                    "Kelas",
                    icon: Icons.school,
                    enabled: false,
                  ),
                  _input(produkController, "Nama Produk", icon: Icons.fastfood),
                  _input(
                    jumlahController,
                    "Jumlah",
                    icon: Icons.confirmation_number,
                    keyboard: TextInputType.number,
                  ),
                  _input(
                    hargaController,
                    "Harga",
                    icon: Icons.payments,
                    keyboard: TextInputType.number,
                  ),

                  const SizedBox(height: 20),

                  /// UPLOAD GAMBAR
                  InkWell(
                    onTap: pilihGambar,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.indigo.withOpacity(0.3),
                        ),
                        color: Colors.indigo.withOpacity(0.05),
                      ),
                      child: pickedImage != null || webImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: kIsWeb
                                  ? Image.memory(webImage!, fit: BoxFit.cover)
                                  : Image.file(pickedImage!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate,
                                  size: 48,
                                  color: Colors.indigo.shade400,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Upload Gambar Produk",
                                  style: GoogleFonts.poppins(
                                    color: Colors.indigo,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: loading ? null : simpanPenitipan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3F51B5),
                        elevation: 12,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "SIMPAN PENITIPAN",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    IconData? icon,
    bool enabled = true,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboard,
        style: GoogleFonts.poppins(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, color: Colors.indigo) : null,
          filled: true,
          fillColor: enabled ? const Color(0xFFF4F6FA) : Colors.grey.shade200,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFF3F51B5), width: 2),
          ),
        ),
      ),
    );
  }
}
