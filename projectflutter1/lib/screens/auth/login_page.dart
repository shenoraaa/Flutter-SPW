import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../siswa/dashboard_siswa.dart';
import '../admin/admin_dashboard_page.dart';
import '../auth/register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  bool loading = false;
  bool obscure = true;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ===============================
  // LOGIN ADMIN & SISWA
  // ===============================
  Future<void> login() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      _showSnack("Lengkapi username & password", Colors.redAccent);
      return;
    }

    setState(() => loading = true);

    try {
      final res = await http.post(
        Uri.parse("http://10.113.3.185/api_spw/login_siswa.php"),
        body: {
          "username": usernameController.text,
          "password": passwordController.text,
        },
      );

      final json = jsonDecode(res.body);

      if (json['status'] == true && json['data'] != null) {
        final role = json['role'];
        final data = json['data'];

        final prefs = await SharedPreferences.getInstance();

        if (role == 'admin') {
          await prefs.setInt('admin_id', data['id']);
          await prefs.setString('admin_username', data['username']);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AdminDashboardPage()),
          );
        } else if (role == 'siswa') {
          final int idSiswa = int.parse(data['id'].toString());

          await prefs.setInt('id_siswa', idSiswa);
          await prefs.setString('username', data['username']);
          await prefs.setString('kelas', data['kelas']);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => DashboardSiswa(idSiswa: idSiswa)),
          );
        }
      } else {
        _showSnack(json['message'] ?? 'Login gagal', Colors.redAccent);
      }
    } catch (e) {
      _showSnack("Terjadi kesalahan", Colors.red);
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
            colors: [Color(0xFFF6F7FB), Color(0xFFEDEFFC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(26),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 30,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _header(),
                    const SizedBox(height: 30),
                    _input(
                      controller: usernameController,
                      label: "Username",
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 18),
                    _input(
                      controller: passwordController,
                      label: "Password",
                      icon: Icons.lock_outline,
                      obscure: obscure,
                      toggle: () {
                        setState(() => obscure = !obscure);
                      },
                    ),
                    const SizedBox(height: 28),
                    _loginButton(),
                    const SizedBox(height: 16),
                    _registerLink(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= UI COMPONENT =================

  Widget _header() => Column(
    children: [
      Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: Colors.indigo,
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.storefront, color: Colors.white, size: 36),
      ),
      const SizedBox(height: 16),
      Text(
        "SPW Penitipan",
        style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      Text(
        "Kelola penitipan & penjualan",
        style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey.shade600),
      ),
    ],
  );

  Widget _input({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
    VoidCallback? toggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: GoogleFonts.poppins(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: toggle != null
            ? IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: toggle,
              )
            : null,
        filled: true,
        fillColor: const Color(0xFFF6F7FB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _loginButton() => SizedBox(
    width: double.infinity,
    height: 54,
    child: ElevatedButton(
      onPressed: loading ? null : login,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        elevation: 8,
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3F51B5), Color(0xFF5C6BC0)],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: loading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(
                  "MASUK",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
        ),
      ),
    ),
  );

  Widget _registerLink() => TextButton(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterPage()),
      );
    },
    child: Text(
      "Belum punya akun? Daftar",
      style: GoogleFonts.poppins(
        fontSize: 13,
        color: Colors.indigo,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
