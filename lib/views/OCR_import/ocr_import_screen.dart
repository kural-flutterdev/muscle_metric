import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/ocr_service.dart';
import '../../providers/import_provider.dart';
import '../../models/import_record.dart';
import '../../core/theme/app_theme.dart';
import 'pdf_import_screen.dart';

class OCRImportScreen extends StatefulWidget {
  const OCRImportScreen({super.key});

  @override
  State<OCRImportScreen> createState() => _OCRImportScreenState();
}

class _OCRImportScreenState extends State<OCRImportScreen> {
  File? _selectedImage;
  bool _isProcessing = false;
  OCRResult? _ocrResult;
  final Map<String, TextEditingController> _fieldControllers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("OCR Fitness Data Import", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: AppTheme.primaryNeon),
            tooltip: 'Import PDF',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const PDFImportScreen()));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Step 1: Select Image Box
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryNeon.withOpacity(0.5), width: 1.5),
              ),
              child: _selectedImage != null
                  ? Image.file(_selectedImage!, fit: BoxFit.contain)
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_a_photo, size: 48, color: AppTheme.primaryNeon),
                        SizedBox(height: 12),
                        Text("Tap to Select Image for OCR Parsing", style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text("Scan gym readings, workout notes, or body reports", style: TextStyle(fontSize: 12, color: AppTheme.textSecondaryDark)),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),

          if (_isProcessing)
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: AppTheme.primaryNeon),
                    SizedBox(height: 12),
                    Text("Extracting fitness text via OCR..."),
                  ],
                ),
              ),
            ),

          // Step 2 & 3: Extracted Fields Review & Edit
          if (_ocrResult != null && !_isProcessing) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("EXTRACTED FIELDS (REVIEW & EDIT)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.0)),
                Chip(
                  label: Text("${_ocrResult!.extractedCount} fields found"),
                  backgroundColor: AppTheme.primaryNeon.withOpacity(0.2),
                  labelStyle: const TextStyle(fontSize: 10, color: AppTheme.primaryNeon, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._fieldControllers.entries.map((entry) {
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: entry.key,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),

            // Step 4: Confirm Save Button
            ElevatedButton.icon(
              onPressed: _confirmSaveImport,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryNeon,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.check_circle),
              label: const Text("CONFIRM & SAVE TO HIVE", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      _selectedImage = File(image.path);
      _isProcessing = true;
      _ocrResult = null;
      _fieldControllers.clear();
    });

    final result = await OCRService.processImage(_selectedImage!);
    result.parsedFields.forEach((key, value) {
      _fieldControllers[key] = TextEditingController(text: value.toString());
    });

    setState(() {
      _isProcessing = false;
      _ocrResult = result;
    });
  }

  void _confirmSaveImport() async {
    if (_ocrResult == null) return;

    final Map<String, dynamic> confirmedData = {};
    _fieldControllers.forEach((key, controller) {
      confirmedData[key] = controller.text;
    });

    final record = ImportRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      sourceType: 'image',
      sourceFileName: _selectedImage?.path.split('/').last ?? 'image.jpg',
      extractedFieldsCount: confirmedData.length,
      rawText: _ocrResult!.rawText,
      parsedData: confirmedData,
      status: 'confirmed',
    );

    await context.read<ImportProvider>().saveImportRecord(record);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OCR Fitness Data confirmed and saved to Hive!")),
      );
      Navigator.pop(context);
    }
  }
}
