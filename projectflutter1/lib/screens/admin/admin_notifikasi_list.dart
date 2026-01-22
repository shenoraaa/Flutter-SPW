import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'admin_kelola_notifikasi.dart';

class AdminNotifikasiListPage extends StatefulWidget {
  const AdminNotifikasiListPage({super.key});

  @override
  State<AdminNotifikasiListPage> createState() =>
      _AdminNotifikasiListPageState();
}

class _AdminNotifikasiListPageState extends State<AdminNotifikasiListPage> {
  Future<List<dynamic>> fetchData() async {
    final res = await http.get(
      Uri.parse("http://10.113.3.185/api_spw/admin_notifikasi_penjualan.php"),
    );
    final json = jsonDecode(res.body);
    return json['data'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifikasi Penjualan"),
        backgroundColor: Colors.indigo,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, index) {
              final item = data[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(item['nama_produk']),
                  subtitle: Text(
                    "Penitip: ${item['nama_penitip']} (${item['kelas']})",
                  ),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminNotifikasiPage(item: item),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
