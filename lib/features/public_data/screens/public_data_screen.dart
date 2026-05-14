import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class PublicDataScreen extends StatefulWidget {
  const PublicDataScreen({super.key});

  @override
  State<PublicDataScreen> createState() => _PublicDataScreenState();
}

class _PublicDataScreenState extends State<PublicDataScreen> {
  List<dynamic> _dataList = [];
  bool _isLoading = false;
  int _currentPage = 0;
  int _totalPages = 0;
  int _totalElements = 0;
  final int _pageSize = 200;
  final TextEditingController _searchController = TextEditingController();
  final String _baseUrl = 'http://localhost:8080/api/public-data';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData({String? query, int page = 0}) async {
    setState(() {
      _isLoading = true;
      _currentPage = page;
    });
    try {
      String url = '$_baseUrl?page=$page&size=$_pageSize';
      String? searchQuery =
          query ??
          (_searchController.text.isNotEmpty ? _searchController.text : null);

      if (searchQuery != null && searchQuery.isNotEmpty) {
        url += '&search=$searchQuery';
      }

      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _dataList = data['content'];
          _totalPages = data['totalPages'];
          _totalElements = data['totalElements'];
        });
      }
    } catch (e) {
      _showSnackBar('Error: $e');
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
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.symmetric(horizontal: 40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: Colors.deepPurple,
                  strokeWidth: 3,
                ),
                const SizedBox(height: 16),
                Text(
                  "Uploading, please wait...",
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );

      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse('$_baseUrl/upload'),
        );
        final fileBytes = result.files.first.bytes;
        if (fileBytes != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'file',
              fileBytes,
              filename: result.files.first.name,
            ),
          );
        } else if (result.files.first.path != null) {
          request.files.add(
            await http.MultipartFile.fromPath('file', result.files.first.path!),
          );
        }

        var response = await request.send();
        final responseBody = await response.stream.bytesToString();
        Navigator.pop(context); // Close loading dialog

        if (response.statusCode == 200) {
          _showSnackBar('Data imported successfully!');
          _fetchData();
        } else {
          _showSnackBar('Upload failed: $responseBody');
        }
      } catch (e) {
        if (mounted) Navigator.pop(context); // Close loading dialog
        _showSnackBar('Error during upload: $e');
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Erode Public Data',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _fetchData(page: _currentPage),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _dataList.isEmpty
                ? _buildEmptyState()
                : _buildDataTable(),
          ),
        ],
      ),
      bottomNavigationBar: _isLoading || _dataList.isEmpty
          ? null
          : _buildPaginationControls(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadExcel,
        label: const Text('Upload Public Data'),
        icon: const Icon(Icons.upload_file),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.deepPurple.withOpacity(0.05),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by Name, Phone or City...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _fetchData();
            },
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
        onChanged: (val) => _fetchData(query: val),
      ),
    );
  }

  Widget _buildDataTable() {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(
            Colors.deepPurple.withOpacity(0.1),
          ),
          columns: const [
            DataColumn(
              label: Text(
                'S.No',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Phone',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'City',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text('Age', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'Gender',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text('DOB', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            DataColumn(
              label: Text(
                'District',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Address',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
          rows: _dataList.asMap().entries.map((entry) {
            int index = entry.key;
            var item = entry.value;
            int serialNumber = (_currentPage * _pageSize) + index + 1;

            return DataRow(
              cells: [
                DataCell(Text(serialNumber.toString())),
                DataCell(Text(item['name'] ?? '')),
                DataCell(Text(item['phone'] ?? '')),
                DataCell(Text(item['city'] ?? '')),
                DataCell(Text(item['age']?.toString() ?? '')),
                DataCell(Text(item['gender'] ?? '')),
                DataCell(Text(item['dob'] ?? '')),
                DataCell(Text(item['district'] ?? '')),
                DataCell(
                  SizedBox(
                    width: 700,
                    child: Text(
                      item['address'] ?? '',
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        'No records found. Please upload the data sheet.',
        style: GoogleFonts.poppins(color: Colors.grey),
      ),
    );
  }

  Widget _buildPaginationControls() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              offset: const Offset(0, -2),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                'Page ${_currentPage + 1} of $_totalPages\n($_totalElements records)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade800,
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPageButton(
                  icon: Icons.chevron_left,
                  onPressed: _currentPage > 0
                      ? () => _fetchData(page: _currentPage - 1)
                      : null,
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${_currentPage + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _buildPageButton(
                  icon: Icons.chevron_right,
                  onPressed: _currentPage < _totalPages - 1
                      ? () => _fetchData(page: _currentPage + 1)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageButton({required IconData icon, VoidCallback? onPressed}) {
    return Container(
      decoration: BoxDecoration(
        color: onPressed == null
            ? Colors.grey.shade100
            : Colors.deepPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: onPressed == null ? Colors.grey : Colors.deepPurple,
        ),
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
