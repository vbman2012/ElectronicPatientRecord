import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../services/patient_service.dart';
import '../core/theme.dart';

class ScanDocumentScreen extends StatefulWidget {
  final String patientId;

  const ScanDocumentScreen({super.key, required this.patientId});

  @override
  State<ScanDocumentScreen> createState() => _ScanDocumentScreenState();
}

class _ScanDocumentScreenState extends State<ScanDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fileNameController = TextEditingController();
  final _issuingAuthorityController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();
  
  String _category = 'report'; // prescription, lab_result, radiology, report, medical_image
  final List<String> _categories = ['prescription', 'lab_result', 'radiology', 'report', 'medical_image'];
  
  DateTime _docDate = DateTime.now();
  bool _saveAsPdf = false;
  File? _selectedFile;
  bool _isUploading = false;

  // OCR Scanner pipeline state
  bool _isScanning = false;
  String? _ocrTextResult;
  String? _scannedImageBase64;

  @override
  void dispose() {
    _fileNameController.dispose();
    _issuingAuthorityController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _fileNameController.text = result.files.single.name;
        // Reset scanner states on new pick
        _ocrTextResult = null;
        _scannedImageBase64 = null;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _docDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _docDate = picked);
    }
  }

  Future<void> _runOcrScanner() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image file first.')),
      );
      return;
    }

    setState(() {
      _isScanning = true;
      _ocrTextResult = null;
    });

    try {
      final service = Provider.of<PatientService>(context, listen: false);
      final response = await service.processScannedImage(_selectedFile!);
      
      setState(() {
        _ocrTextResult = response['ocr_text'];
        _scannedImageBase64 = response['processed_image'];
        if (_ocrTextResult != null && _ocrTextResult!.isNotEmpty) {
          _notesController.text = 'OCR Scanned Text:\n$_ocrTextResult';
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image enhancement & OCR completed successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scanner error: $e. Using manual mode.'), backgroundColor: AppTheme.warningColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _uploadDocument() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a file to upload')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    try {
      final service = Provider.of<PatientService>(context, listen: false);
      await service.uploadDocument(
        widget.patientId,
        file: _selectedFile!,
        fileName: _fileNameController.text.trim(),
        category: _category,
        docDate: _docDate,
        issuingAuthority: _issuingAuthorityController.text.trim().isEmpty ? null : _issuingAuthorityController.text.trim(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        tags: _tagsController.text.trim().isEmpty ? null : _tagsController.text.trim(),
        saveAsPdf: _saveAsPdf,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Medical document uploaded successfully')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e'), backgroundColor: AppTheme.errorColor),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Medical Document'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Document Scan & Upload',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Upload PDF prescriptions or scan image logs using OCR computer vision enhancements.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // File Selection Box
              InkWell(
                onTap: _pickFile,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderCol, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.cloud_upload_outlined, size: 40, color: AppTheme.primaryColor),
                      const SizedBox(height: 8),
                      Text(
                        _selectedFile == null ? 'Select Clinical File' : 'File Selected',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedFile == null ? 'Supports JPG, PNG, PDF' : _selectedFile!.path.split('/').last,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Scanner Trigger
              if (_selectedFile != null && !_selectedFile!.path.toLowerCase().endsWith('.pdf')) ...[
                OutlinedButton.icon(
                  onPressed: _isScanning ? null : _runOcrScanner,
                  icon: const Icon(Icons.document_scanner),
                  label: _isScanning 
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Scan with OpenCV + OCR'),
                ),
                const SizedBox(height: 16),
              ],

              // OCR Results Banner
              if (_ocrTextResult != null) ...[
                Card(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.check_circle_outline, color: AppTheme.successColor, size: 18),
                            SizedBox(width: 8),
                            Text('OCR Text Extracted', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _ocrTextResult!,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // File name
              TextFormField(
                controller: _fileNameController,
                decoration: const InputDecoration(
                  labelText: 'Document Name *',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter document name';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category & PDF convert row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                      ),
                      items: _categories.map((c) {
                        return DropdownMenuItem(value: c, child: Text(c.toUpperCase()));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _category = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Save as PDF toggle (If image)
              if (_selectedFile != null && !_selectedFile!.path.toLowerCase().endsWith('.pdf')) ...[
                SwitchListTile(
                  title: const Text('Convert Image to PDF'),
                  subtitle: const Text('Merges scanned document into a clinical PDF layout'),
                  value: _saveAsPdf,
                  activeColor: AppTheme.primaryColor,
                  onChanged: (val) => setState(() => _saveAsPdf = val),
                ),
                const SizedBox(height: 8),
              ],

              // Document Date
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderCol),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Document Issue Date', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                            '${_docDate.year}-${_docDate.month.toString().padLeft(2, '0')}-${_docDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Issuing Authority
              TextFormField(
                controller: _issuingAuthorityController,
                decoration: const InputDecoration(
                  labelText: 'Issuing Authority / Laboratory',
                  hintText: 'City General Lab, Dr. Smith Clinic...',
                ),
              ),
              const SizedBox(height: 16),

              // Tags
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags (comma separated)',
                  hintText: 'blood, urgent, report...',
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Findings summary / Notes',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isUploading || _isScanning ? null : _uploadDocument,
                child: _isUploading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Upload Document'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
