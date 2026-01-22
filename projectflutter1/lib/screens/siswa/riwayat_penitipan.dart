import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'detail_penitipan.dart';
import 'edit_penitipan.dart';

class RiwayatPenitipanPage extends StatefulWidget {
  const RiwayatPenitipanPage({super.key});

  @override
  State<RiwayatPenitipanPage> createState() => _RiwayatPenitipanPageState();
}

class _RiwayatPenitipanPageState extends State<RiwayatPenitipanPage> {
  List dataPenitipan = [];
  bool isLoading = true;
  int idSiswa = 0;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    idSiswa = prefs.getInt('id_siswa') ?? 0;

    if (idSiswa != 0) {
      fetchRiwayat();
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchRiwayat() async {
    setState(() => isLoading = true);

    final uri = Uri.parse(
      "http://10.113.3.185/api_spw/riwayat_penitipan.php?id=$idSiswa",
    );

    try {
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        setState(() {
          dataPenitipan = json.decode(response.body);
          isLoading = false;
        });
      } else {
        showError("Server error ${response.statusCode}");
      }
    } catch (e) {
      showError(e.toString());
    }
  }

  void showError(String msg) {
    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= DELETE =================

  Future<void> _confirmDelete(int idPenitipan) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Hapus Penitipan"),
        content: const Text("Yakin ingin menghapus penitipan ini?"),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Hapus"),
            onPressed: () async {
              Navigator.pop(context);
              await _deletePenitipan(idPenitipan);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deletePenitipan(int idPenitipan) async {
    final prefs = await SharedPreferences.getInstance();
    final idSiswa = prefs.getInt('id_siswa') ?? 0;

    final res = await http.post(
      Uri.parse("http://10.113.3.185/api_spw/delete_penitipan.php"),
      body: {
        'id_penitipan': idPenitipan.toString(),
        'id_siswa': idSiswa.toString(),
      },
    );

    final jsonRes = jsonDecode(res.body);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(jsonRes['message'])));

    if (jsonRes['success'] == true) {
      fetchRiwayat();
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Penitipan'),
        backgroundColor: Colors.indigo,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dataPenitipan.isEmpty
          ? const Center(child: Text('Belum ada penitipan'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: dataPenitipan.length,
              itemBuilder: (context, index) {
                final item = dataPenitipan[index];
                final gambarUrl = item['gambar_url'];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: gambarUrl == null || gambarUrl == ""
                          ? const Icon(
                              Icons.image_not_supported,
                              size: 40,
                              color: Colors.grey,
                            )
                          : Image.network(
                              gambarUrl,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            ),
                    ),
                    title: Text(
                      item['nama_produk'] ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${item['tanggal']}\n"
                      "Jumlah: ${item['jumlah']} | Harga: Rp ${item['harga']}",
                    ),
                    isThreeLine: true,

                    // ======= POPUP MENU =======
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditPenitipanPage(data: item),
                            ),
                          ).then((_) => fetchRiwayat());
                        } else if (value == 'delete') {
                          _confirmDelete(int.parse(item['id'].toString()));
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPenitipanPage(data: item),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
