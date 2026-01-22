import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EditPenitipanPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const EditPenitipanPage({super.key, required this.data});

  @override
  State<EditPenitipanPage> createState() => _EditPenitipanPageState();
}

class _EditPenitipanPageState extends State<EditPenitipanPage> {
  late TextEditingController namaCtrl;
  late TextEditingController jumlahCtrl;
  late TextEditingController hargaCtrl;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    namaCtrl = TextEditingController(text: widget.data['nama_produk']);
    jumlahCtrl = TextEditingController(text: widget.data['jumlah'].toString());
    hargaCtrl = TextEditingController(text: widget.data['harga'].toString());
  }

  Future<void> submit() async {
    setState(() => loading = true);

    final prefs = await SharedPreferences.getInstance();
    final idSiswa = prefs.getInt('id_siswa') ?? 0;

    final res = await http.post(
      Uri.parse("http://10.113.3.185/api_spw/update_penitipan.php"),
      body: {
        'id_penitipan': widget.data['id'].toString(),
        'id_siswa': idSiswa.toString(),
        'nama_produk': namaCtrl.text,
        'jumlah': jumlahCtrl.text,
        'harga': hargaCtrl.text,
      },
    );

    final json = jsonDecode(res.body);

    setState(() => loading = false);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(json['message'])));

    if (json['success'] == true) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Penitipan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaCtrl,
              decoration: const InputDecoration(labelText: "Nama Produk"),
            ),
            TextField(
              controller: jumlahCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Jumlah"),
            ),
            TextField(
              controller: hargaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga"),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : submit,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("SIMPAN PERUBAHAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
