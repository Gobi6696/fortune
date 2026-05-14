import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<dynamic>> _data = {
    'dailyReports': [],
    'requests': [],
    'grns': [],
    'indents': [],
  };
  bool _isLoading = false;
  final String _baseUrl = 'http://localhost:8080/api/stores';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse('$_baseUrl/all'));
      if (response.statusCode == 200) {
        setState(() {
          _data = Map<String, List<dynamic>>.from(json.decode(response.body));
        });
      }
    } catch (e) {
      _showSnackBar('Error fetching data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _uploadExcel() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );

    if (result != null) {
      setState(() => _isLoading = true);
      try {
        var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/upload'));
        
        final fileBytes = result.files.first.bytes;
        if (fileBytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'file', fileBytes, filename: result.files.first.name));
        } else if (result.files.first.path != null) {
          request.files.add(await http.MultipartFile.fromPath('file', result.files.first.path!));
        }

        var response = await request.send();
        if (response.statusCode == 200) {
          _showSnackBar('Stores data uploaded successfully!');
          _fetchData();
        } else {
          _showSnackBar('Upload failed.');
        }
      } catch (e) {
        _showSnackBar('Error: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Stores Management', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchData),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Daily Report'),
            Tab(text: 'Requests'),
            Tab(text: 'GRN'),
            Tab(text: 'Indent'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildTable('dailyReports', _dailyReportColumns),
                _buildTable('requests', _requestColumns),
                _buildTable('grns', _grnColumns),
                _buildTable('indents', _indentColumns),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadExcel,
        label: const Text('Upload Stores Excel'),
        icon: const Icon(Icons.upload_file),
        backgroundColor: Colors.teal,
      ),
    );
  }

  Widget _buildTable(String key, List<String> columns) {
    final list = _data[key] ?? [];
    if (list.isEmpty) return _buildEmptyState();

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(Colors.teal.withOpacity(0.1)),
          columns: columns.map((c) => DataColumn(label: Text(c, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
          rows: list.map((item) {
            return DataRow(cells: _getRowCells(key, item));
          }).toList(),
        ),
      ),
    );
  }

  List<DataCell> _getRowCells(String key, dynamic item) {
    if (key == 'dailyReports') {
      return [
        DataCell(Text(item['date'] ?? '')),
        DataCell(Text(item['openingStockOp'] ?? '')),
        DataCell(Text(item['purchasesOp'] ?? '')),
        DataCell(Text(item['issuesOp'] ?? '')),
        DataCell(Text(item['closingStockOp'] ?? '')),
        DataCell(Text(item['requestsReceived'] ?? '')),
      ];
    } else if (key == 'requests') {
      return [
        DataCell(Text(item['requestNo'] ?? '')),
        DataCell(Text(item['department'] ?? '')),
        DataCell(Text(item['itemName'] ?? '')),
        DataCell(Text(item['qtyRequested']?.toString() ?? '')),
        DataCell(Text(item['qtyIssued']?.toString() ?? '')),
        DataCell(Text(item['status'] ?? '')),
      ];
    } else if (key == 'grns') {
      return [
        DataCell(Text(item['gateEntryNo'] ?? '')),
        DataCell(Text(item['date'] ?? '')),
        DataCell(Text(item['vendor'] ?? '')),
        DataCell(Text(item['itemName'] ?? '')),
        DataCell(Text(item['qtyReceived'] ?? '')),
      ];
    } else {
      return [
        DataCell(Text(item['indentNo'] ?? '')),
        DataCell(Text(item['indentDate'] ?? '')),
        DataCell(Text(item['itemName'] ?? '')),
        DataCell(Text(item['qty'] ?? '')),
        DataCell(Text(item['status'] ?? '')),
      ];
    }
  }

  Widget _buildEmptyState() {
    return Center(child: Text('No data. Please upload stores Excel sheet.', style: GoogleFonts.poppins(color: Colors.grey)));
  }

  final List<String> _dailyReportColumns = ['Date', 'Op Stock', 'Purchases', 'Issues', 'Cl Stock', 'Req Rcv'];
  final List<String> _requestColumns = ['Req No', 'Dept', 'Item', 'Qty Req', 'Qty Iss', 'Status'];
  final List<String> _grnColumns = ['Gate No', 'Date', 'Vendor', 'Item', 'Qty Rcv'];
  final List<String> _indentColumns = ['Indent No', 'Date', 'Item', 'Qty', 'Status'];
}
