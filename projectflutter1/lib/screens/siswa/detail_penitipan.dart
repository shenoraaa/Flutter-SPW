import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailPenitipanPage extends StatefulWidget {
  final Map<String, dynamic> data;

  const DetailPenitipanPage({super.key, required this.data});

  @override
  State<DetailPenitipanPage> createState() => _DetailPenitipanPageState();
}

class _DetailPenitipanPageState extends State<DetailPenitipanPage> {
  late String status;

  @override
  void initState() {
    super.initState();
    status = widget.data['status'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Penitipan'),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _item("Nama Produk", widget.data['produk']),
            _item("Jumlah", widget.data['jumlah'].toString()),
            _item("Harga", "Rp ${widget.data['harga']}"),
            _item(
              "Tanggal",
              DateFormat('dd MMMM yyyy').format(widget.data['tanggal']),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const Text(
                  "Status: ",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(status),
                  backgroundColor: status == "Sudah Diambil"
                      ? Colors.green
                      : Colors.orange,
                  labelStyle: const TextStyle(color: Colors.white),
                ),
              ],
            ),

            const Spacer(),

            if (status != "Sudah Diambil")
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle),
                  label: const Text("AMBIL BARANG"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      status = "Sudah Diambil";
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Barang berhasil diambil")),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _item(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
