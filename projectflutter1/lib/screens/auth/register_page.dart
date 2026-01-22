import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final kelasController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _fade;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _fade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    usernameController.dispose();
    passwordController.dispose();
    kelasController.dispose();
    super.dispose();
  }

  // ===============================
  // REGISTER SISWA
  // ===============================
  Future<void> register() async {
    if (usernameController.text.isEmpty ||
        passwordController.text.isEmpty ||
        kelasController.text.isEmpty) {
      _showSnack('Lengkapi semua data', Colors.redAccent);
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse("http://10.113.3.185/api_spw/register_siswa.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "username": usernameController.text,
          "password": passwordController.text,
          "kelas": kelasController.text,
        }),
      );

      final json = jsonDecode(response.body);

      _showSnack(
        json['message'] ?? 'Registrasi gagal',
        json['status'] == true ? Colors.green : Colors.redAccent,
      );

      if (json['status'] == true) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showSnack('Gagal terhubung ke server', Colors.redAccent);
    } finally {
      setState(() => loading = false);
    }
  }

  void _showSnack(String msg, Color color) {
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3F51B5), Color(0xFF2196F3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: FadeTransition(
              opacity: _fade,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.96),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 35,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _header(),
                    const SizedBox(height: 28),
                    _title(),
                    const SizedBox(height: 30),
                    _input(
                      controller: usernameController,
                      label: 'Username',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 18),
                    _input(
                      controller: kelasController,
                      label: 'Kelas',
                      icon: Icons.school_outlined,
                    ),
                    const SizedBox(height: 18),
                    _input(
                      controller: passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline,
                      obscure: true,
                    ),
                    const SizedBox(height: 30),
                    _registerButton(),
                    const SizedBox(height: 16),
                    _loginLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===============================
  // UI COMPONENTS
  // ===============================

  Widget _header() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF3F51B5), Color(0xFF2196F3)],
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const Icon(Icons.person_add_alt_1, color: Colors.white, size: 30),
        const SizedBox(width: 12),
        Text(
          'SPW Penitipan',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _title() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Buat Akun',
        style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 6),
      Text(
        'Daftarkan akun penitipanmu',
        style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
      ),
    ],
  );

  Widget _registerButton() => SizedBox(
    width: double.infinity,
    height: 54,
    child: ElevatedButton(
      onPressed: loading ? null : register,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3F51B5),
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: loading
          ? const CircularProgressIndicator(color: Colors.white)
          : Text(
              'DAFTAR',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
    ),
  );

  Widget _loginLink() => Center(
    child: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: RichText(
        text: TextSpan(
          text: 'Sudah punya akun? ',
          style: GoogleFonts.poppins(color: Colors.grey.shade700, fontSize: 13),
          children: [
            TextSpan(
              text: 'Login',
              style: GoogleFonts.poppins(
                color: const Color(0xFF3F51B5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF3F51B5)),
        filled: true,
        fillColor: const Color(0xFFF1F8F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF3F51B5), width: 2),
        ),
      ),
    );
  }
}
