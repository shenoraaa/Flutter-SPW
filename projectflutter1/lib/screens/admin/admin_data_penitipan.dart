import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:excel/excel.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

// KHUSUS WEB
import 'dart:html' as html;

class AdminDataPenitipanPage extends StatefulWidget {
  const AdminDataPenitipanPage({super.key});

  @override
  State<AdminDataPenitipanPage> createState() => _AdminDataPenitipanPageState();
}

class _AdminDataPenitipanPageState extends State<AdminDataPenitipanPage> {
  bool loading = true;
  List<Map<String, dynamic>> penitipanList = [];

  final String apiUrl = "http://10.113.3.185/api_spw/admin_penitipan.php";

  @override
  void initState() {
    super.initState();
    fetchPenitipan();
  }

  // ===============================
  // FETCH DATA
  // ===============================
  Future<void> fetchPenitipan() async {
    try {
      setState(() => loading = true);

      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode != 200) {
        throw Exception("Server error ${response.statusCode}");
      }

      final jsonData = jsonDecode(response.body);

      if (jsonData['status'] == true) {
        setState(() {
          penitipanList = List<Map<String, dynamic>>.from(jsonData['data']);
          loading = false;
        });
      } else {
        throw Exception("Gagal mengambil data");
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ===============================
  // EXPORT EXCEL (WEB + MOBILE)
  // ===============================
  Future<void> exportToExcel() async {
    if (penitipanList.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Tidak ada data")));
      return;
    }

    final excel = Excel.createExcel();
    excel.delete('Sheet1');

    // ===============================
    // HEADER STYLE
    // ===============================
    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );

    // ===============================
    // FUNCTION BUAT ISI SHEET
    // ===============================
    void isiSheet(String sheetName, List<Map<String, dynamic>> data) {
      final Sheet sheet = excel[sheetName];
      excel.setDefaultSheet(sheetName);

      final headers = [
        'ID',
        'Nama Penitip',
        'Kelas',
        'Nama Produk',
        'Jumlah',
        'Harga',
        'Total',
        'Tanggal',
      ];

      // HEADER
      sheet.appendRow(headers.map((e) => TextCellValue(e)).toList());
      for (int i = 0; i < headers.length; i++) {
        sheet
                .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
                .cellStyle =
            headerStyle;
      }

      int totalKeseluruhan = 0;

      // DATA
      for (var item in data) {
        final int jumlah = int.parse(item['jumlah'].toString());
        final int harga = int.parse(item['harga'].toString());
        final int total = jumlah * harga;
        totalKeseluruhan += total;

        sheet.appendRow([
          IntCellValue(int.parse(item['id'].toString())),
          TextCellValue(item['nama_penitip']),
          TextCellValue(item['kelas']),
          TextCellValue(item['nama_produk']),
          IntCellValue(jumlah),
          IntCellValue(harga),
          IntCellValue(total),
          TextCellValue(item['tanggal']),
        ]);
      }

      // TOTAL
      sheet.appendRow([]);
      sheet.appendRow([
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue('TOTAL'),
        IntCellValue(totalKeseluruhan),
        TextCellValue(''),
      ]);

      sheet.cell(CellIndex.indexByString("F${sheet.maxRows}")).cellStyle =
          CellStyle(bold: true);

      sheet.cell(CellIndex.indexByString("G${sheet.maxRows}")).cellStyle =
          CellStyle(bold: true);

      // FOOTER
      sheet.appendRow([]);
      sheet.appendRow([
        TextCellValue('Dicetak oleh Admin'),
        TextCellValue(
          'Tanggal: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
        ),
      ]);

      // AUTO WIDTH
      for (int i = 0; i < headers.length; i++) {
        sheet.setColumnAutoFit(i);
      }
    }

    // ===============================
    // 1️⃣ SHEET SEMUA KELAS
    // ===============================
    isiSheet('Semua Kelas', penitipanList);

    // ===============================
    // 2️⃣ SHEET PER KELAS
    // ===============================
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var item in penitipanList) {
      final kelas = item['kelas'].toString();
      grouped.putIfAbsent(kelas, () => []);
      grouped[kelas]!.add(item);
    }

    grouped.forEach((kelas, data) {
      isiSheet('Kelas $kelas', data);
    });

    // ===============================
    // SAVE / DOWNLOAD
    // ===============================
    final bytes = excel.encode();
    final Uint8List data = Uint8List.fromList(bytes!);

    if (kIsWeb) {
      final blob = html.Blob([
        data,
      ], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');

      final url = html.Url.createObjectUrlFromBlob(blob);

      html.AnchorElement(href: url)
        ..setAttribute(
          "download",
          "Rekapan_Penitipan_${DateTime.now().millisecondsSinceEpoch}.xlsx",
        )
        ..click();

      html.Url.revokeObjectUrl(url);
      return;
    }

    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/Rekapan_Penitipan.xlsx';
    final file = File(filePath);

    await file.writeAsBytes(data);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Excel tersimpan di:\n$filePath")));
  }

  // ===============================
  // UI
  // ===============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Penitipan'),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => fetchPenitipan(),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : penitipanList.isEmpty
          ? const Center(child: Text('Data kosong'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: penitipanList.length,
                    itemBuilder: (context, index) {
                      final item = penitipanList[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          title: Text(item['nama_produk'] ?? '-'),
                          subtitle: Text(
                            "Penitip: ${item['nama_penitip']}\n"
                            "Kelas: ${item['kelas']}\n"
                            "Jumlah: ${item['jumlah']}\n"
                            "Harga: Rp ${item['harga']}\n"
                            "Tanggal: ${item['tanggal']}",
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton.icon(
                    onPressed: () => exportToExcel(),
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
    );
  }
}
