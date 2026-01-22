import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:excel/excel.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class AdminPemasukanPage extends StatefulWidget {
  const AdminPemasukanPage({super.key});

  @override
  State<AdminPemasukanPage> createState() => _AdminPemasukanPageState();
}

class _AdminPemasukanPageState extends State<AdminPemasukanPage> {
  List<Map<String, dynamic>> pemasukanList = [
    {"id": "1", "tanggal": "30-12-2025", "jumlah": 50000},
    {"id": "2", "tanggal": "29-12-2025", "jumlah": 75000},
  ];

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _jumlahController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  void tambahPemasukan() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        pemasukanList.add({
          "id": DateTime.now().millisecondsSinceEpoch.toString(),
          "tanggal": DateFormat('dd-MM-yyyy').format(selectedDate),
          "jumlah": int.parse(_jumlahController.text),
        });
      });
      _jumlahController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pemasukan berhasil ditambahkan')),
      );
    }
  }

  void hapusPemasukan(String id) {
    setState(() {
      pemasukanList.removeWhere((element) => element['id'] == id);
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Pemasukan berhasil dihapus')));
  }

  Future<void> pilihTanggal(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> exportToExcel() async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Pemasukan'];

    // Header
    sheetObject.appendRow([
      TextCellValue('ID'),
      TextCellValue('Tanggal'),
      TextCellValue('Jumlah'),
    ]);

    // Data
    for (var item in pemasukanList) {
      sheetObject.appendRow([item['id'], item['tanggal'], item['jumlah']]);
    }

    // Simpan file
    Directory? directory = await getApplicationDocumentsDirectory();
    String filePath = "${directory.path}/Pemasukan.xlsx";
    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('File Excel berhasil disimpan di: $filePath')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemasukan Harian'),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Form Input Pemasukan
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _jumlahController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Pemasukan',
                      border: OutlineInputBorder(),
                      prefixText: 'Rp ',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Masukkan jumlah pemasukan';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Tanggal: ${DateFormat('dd-MM-yyyy').format(selectedDate)}',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => pilihTanggal(context),
                        child: const Text('Pilih Tanggal'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: tambahPemasukan,
                    child: const Text('Tambah Pemasukan'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 10),
            const Text(
              'Daftar Pemasukan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            // List Pemasukan
            Expanded(
              child: ListView.builder(
                itemCount: pemasukanList.length,
                itemBuilder: (context, index) {
                  final item = pemasukanList[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text('Rp ${item['jumlah']}'),
                      subtitle: Text('Tanggal: ${item['tanggal']}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Hapus Pemasukan'),
                              content: const Text(
                                'Yakin ingin menghapus data ini?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    hapusPemasukan(item['id']);
                                  },
                                  child: const Text(
                                    'Hapus',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            // Tombol Export Excel
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: ElevatedButton.icon(
                onPressed: exportToExcel,
                icon: const Icon(Icons.download),
                label: const Text('Download Rekapan Excel'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
