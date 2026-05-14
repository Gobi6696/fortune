import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  List<dynamic> _students = [];
  bool _isLoading = false;
  final String _baseUrl = 'http://localhost:8080/api/students'; 

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  Future<void> _fetchStudents() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse(_baseUrl));
      if (response.statusCode == 200) {
        setState(() {
          _students = json.decode(response.body);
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
        final fileName = result.files.first.name;

        if (fileBytes != null) {
          request.files.add(http.MultipartFile.fromBytes(
            'file',
            fileBytes,
            filename: fileName,
          ));
        } else if (result.files.first.path != null) {
           request.files.add(await http.MultipartFile.fromPath(
            'file',
            result.files.first.path!,
          ));
        }

        var response = await request.send();
        if (response.statusCode == 200) {
          _showSnackBar('Data uploaded successfully!');
          _fetchStudents();
        } else {
          _showSnackBar('Upload failed with status: ${response.statusCode}');
        }
      } catch (e) {
        _showSnackBar('Error uploading file: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mall Students Data', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchStudents,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _students.isEmpty
                      ? _buildEmptyState()
                      : _buildStudentList(),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadExcel,
        label: const Text('Upload Excel'),
        icon: const Icon(Icons.upload_file),
        backgroundColor: Colors.indigo,
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.indigo.withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Total Records: ${_students.length}',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
          const Icon(Icons.people, color: Colors.indigo),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No data available',
            style: GoogleFonts.poppins(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload an Excel sheet to see students',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList() {
    return ListView.builder(
      itemCount: _students.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final student = _students[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigo[100],
              child: const Icon(Icons.person, color: Colors.indigo),
            ),
            title: Text(
              'Mobile: ${student['mobileNumber']}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('Count: ${student['count'] ?? 'N/A'}'),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
          ),
        );
      },
    );
  }
}
