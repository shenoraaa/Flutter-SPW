import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AdminNotifikasiPage extends StatefulWidget {
  final Map<String, dynamic> item;

  const AdminNotifikasiPage({super.key, required this.item});

  @override
  State<AdminNotifikasiPage> createState() =>
      _AdminPenjualanNotifikasiPageState();
}

class _AdminPenjualanNotifikasiPageState extends State<AdminNotifikasiPage> {
  int terjual = 0;

  @override
  Widget build(BuildContext context) {
    final stok = int.parse(widget.item['jumlah'].toString());
    final harga = int.parse(widget.item['harga'].toString());
    final sisa = stok - terjual;
    final omset = terjual * harga;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifikasi Penjualan"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item['nama_produk'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),
                Text("Penitip : ${widget.item['nama_penitip']}"),
                Text(
                  "Tanggal : ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                ),

                const Divider(height: 32),

                Text("Stok Awal : $stok"),
                Text("Harga     : Rp ${NumberFormat('#,###').format(harga)}"),

                const SizedBox(height: 24),

                const Text(
                  "Terjual Hari Ini",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle),
                      onPressed: terjual > 0
                          ? () => setState(() => terjual--)
                          : null,
                    ),
                    Text(
                      terjual.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: terjual < stok
                          ? () => setState(() => terjual++)
                          : null,
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  "Omset Hari Ini : Rp ${NumberFormat('#,###').format(omset)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                Text("Sisa Stok : $sisa pcs"),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: const Text("Kirim Notifikasi"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: terjual == 0
                        ? null
                        : () async {
                            final res = await http.post(
                              Uri.parse(
                                "http://10.113.3.185/api_spw/kirim_notifikasi_penjualan.php",
                              ),
                              body: {
                                'id_penitipan': widget.item['id'],
                                'id_siswa': widget.item['id_siswa'],
                                'jumlah_terjual': terjual.toString(),
                                'nama_produk': widget.item['nama_produk'],
                              },
                            );

                            final json = jsonDecode(res.body);

                            if (json['success'] == true) {
                              showDialog(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Sukses"),
                                  content: const Text(
                                    "Notifikasi berhasil dikirim ke siswa 🎉",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        Navigator.pop(context);
                                      },
                                      child: const Text("OK"),
                                    ),
                                  ],
                                ),
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
