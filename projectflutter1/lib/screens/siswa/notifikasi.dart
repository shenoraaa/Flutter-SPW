import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class NotifikasiPage extends StatefulWidget {
  final int idSiswa;

  const NotifikasiPage({super.key, required this.idSiswa});

  @override
  State<NotifikasiPage> createState() => _NotifikasiPageState();
}

class _NotifikasiPageState extends State<NotifikasiPage> {
  Future<List<dynamic>> fetchNotif() async {
    final res = await http.get(
      Uri.parse(
        "http://10.113.3.185/api_spw/notifikasi_siswa.php?id_siswa=${widget.idSiswa}",
      ),
    );

    if (res.statusCode != 200) {
      throw Exception("Gagal mengambil data notifikasi");
    }

    final json = jsonDecode(res.body);
    return json['data'];
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'terjual':
        return Colors.green;
      case 'diambil':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: Colors.indigo,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: fetchNotif(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Belum ada notifikasi"));
          }

          final data = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final n = data[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _statusColor(n['status']),
                    child: const Icon(Icons.notifications, color: Colors.white),
                  ),
                  title: Text(
                    n['nama_produk'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(n['pesan']),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat(
                          'dd MMM yyyy',
                        ).format(DateTime.parse(n['created_at'])),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
