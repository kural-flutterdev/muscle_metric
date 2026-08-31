import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/pdf_service.dart';
import '../../services/ocr_service.dart';
import '../../providers/import_provider.dart';
import '../../models/import_record.dart';
import '../../core/theme/app_theme.dart';

class PDFImportScreen extends StatefulWidget {
  const PDFImportScreen({super.key});

  @override
  State<PDFImportScreen> createState() => _PDFImportScreenState();
}

class _PDFImportScreenState extends State<PDFImportScreen> {
  File? _pdfFile;
  bool _isExtracting = false;
  String _extractedText = '';
  final Map<String, TextEditingController> _fieldControllers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PDF Fitness Document Import", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.primaryNeon.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                const Icon(Icons.picture_as_pdf, size: 48, color: AppTheme.accentAmber),
                const SizedBox(height: 12),
                Text(
                  _pdfFile != null ? _pdfFile!.path.split('/').last : "Select PDF Document",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _selectPDFFile,
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryNeon, foregroundColor: Colors.black),
                  child: const Text("CHOOSE PDF FILE"),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_isExtracting)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(child: CircularProgressIndicator(color: AppTheme.primaryNeon)),
            ),

          if (_fieldControllers.isNotEmpty && !_isExtracting) ...[
            const Text("DETECTED FITNESS DATA (REVIEW BEFORE SAVING)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0)),
            const SizedBox(height: 12),
            ..._fieldControllers.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: entry.value,
                    decoration: InputDecoration(labelText: entry.key, border: InputBorder.none),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _confirmSavePDFData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.save),
              label: const Text("CONFIRM & SAVE TO HIVE", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  void _selectPDFFile() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    setState(() {
      _pdfFile = File(file.path);
      _isExtracting = true;
      _fieldControllers.clear();
    });

    final extracted = await PDFService.extractTextFromPDF(_pdfFile!);
    final parsed = OCRService.parseFitnessText(extracted);

    parsed.forEach((k, v) {
      _fieldControllers[k] = TextEditingController(text: v.toString());
    });

    setState(() {
      _extractedText = extracted;
      _isExtracting = false;
    });
  }

  void _confirmSavePDFData() async {
    final Map<String, dynamic> data = {};
    _fieldControllers.forEach((k, v) => data[k] = v.text);

    final record = ImportRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      sourceType: 'pdf',
      sourceFileName: _pdfFile?.path.split('/').last ?? 'document.pdf',
      extractedFieldsCount: data.length,
      rawText: _extractedText,
      parsedData: data,
      status: 'confirmed',
    );

    await context.read<ImportProvider>().saveImportRecord(record);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PDF Report data confirmed and saved to Hive!")));
      Navigator.pop(context);
    }
  }
}
