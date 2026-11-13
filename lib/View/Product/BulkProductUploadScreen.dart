import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Repository/ProductRepository.dart';
import '../../Service/FileExportService.dart';
import '../../Styles/Color.dart';

class BulkProductUploadScreen extends StatefulWidget {
  const BulkProductUploadScreen({super.key});

  @override
  State<BulkProductUploadScreen> createState() => _BulkProductUploadScreenState();
}

class _BulkProductUploadScreenState extends State<BulkProductUploadScreen> {
  final TextEditingController _pasteController = TextEditingController();

  List<int>? _selectedFileBytes;
  String? _selectedFileName;
  int? _selectedFileSize;

  bool _isUploading = false;
  bool _isDownloading = false;
  Map<String, dynamic>? _importResult;
  String? _errorMessage;

  // 0 = Select File, 1 = Paste CSV text
  int _uploadMethodIndex = 0;

  @override
  void dispose() {
    _pasteController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls', 'csv'],
      );

      if (files.isNotEmpty) {
        final file = files.first;
        final bytes = await file.readAsBytes();
        final size = file.lengthSync() ?? bytes.length;
        setState(() {
          _selectedFileBytes = bytes;
          _selectedFileName = file.name;
          _selectedFileSize = size;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _downloadTemplate(String format) async {
    setState(() => _isDownloading = true);
    try {
      final repo = context.read<ProductRepository>();
      final bytes = await repo.downloadSampleTemplate(format: format);

      final mime = format == 'csv'
          ? 'text/csv'
          : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

      await FileExportService.saveAndShare(
        bytes: bytes,
        fileName: 'shopaide_sample_grocery_products.$format',
        mimeType: mime,
      );

      if (mounted) {
        SuccessSnackBar.show(context, message: 'Template ready to save/share!');
      }
    } catch (e) {
      if (mounted) {
        WarningSnackBar.show(context, message: 'Failed to download template: $e');
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  Future<void> _performUpload() async {
    List<int> bytesToUpload;
    String fileName;

    if (_uploadMethodIndex == 0) {
      if (_selectedFileBytes == null || _selectedFileName == null) {
        setState(() => _errorMessage = 'Please choose an Excel (.xlsx) or CSV file first.');
        return;
      }
      bytesToUpload = _selectedFileBytes!;
      fileName = _selectedFileName!;
    } else {
      final text = _pasteController.text.trim();
      if (text.isEmpty) {
        setState(() => _errorMessage = 'Please paste CSV rows or table content.');
        return;
      }
      bytesToUpload = utf8.encode(text);
      fileName = 'pasted_products_${DateTime.now().millisecondsSinceEpoch}.csv';
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
      _importResult = null;
    });

    try {
      final repo = context.read<ProductRepository>();
      final result = await repo.bulkUploadProducts(
        fileBytes: bytesToUpload,
        fileName: fileName,
      );

      setState(() {
        _isUploading = false;
        _importResult = result;
      });

      final successCount = result['successCount'] ?? 0;
      final totalRows = result['totalRows'] ?? 0;

      if (mounted) {
        if (successCount > 0) {
          SuccessSnackBar.show(
            context,
            message: '$successCount of $totalRows products added successfully!',
          );
          // Refresh products list in background so it's fresh when navigating back
          context.read<ProductBloc>().add(LoadProduct());
        } else {
          WarningSnackBar.show(
            context,
            message: 'No products were added. Please check the error details below.',
          );
        }
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
        _errorMessage = 'Upload failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return GlobalScaffold(
      title: loc.bulkUploadProducts,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Header Card
            _buildInfoCard(),
            const SizedBox(height: 16),

            // Step 1: Download Sample Card
            _buildDownloadCard(loc),
            const SizedBox(height: 16),

            // Step 2: Upload File Card
            _buildUploadCard(loc),
            const SizedBox(height: 16),

            // Error Banner
            if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red.shade800, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action Button
            PrimaryButton(
              text: _isUploading ? loc.importingProducts : loc.importProducts,
              icon: _isUploading ? null : Icons.cloud_upload_outlined,
              isLoading: _isUploading,
              onPressed: _isUploading ? null : _performUpload,
            ),
            const SizedBox(height: 20),

            // Result Breakdown
            if (_importResult != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.primaryColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome, color: color.primaryColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'এক্সেল ফাইল বা CSV আপলোড করে একসাথে দোকানের সমস্ত পণ্য যুক্ত করুন। '
              'বাংলা ও ইংরেজি উভয় ধরনের হেডিং সাপোর্ট করে।',
              style: TextStyle(fontSize: 13, color: color.textPrimaryColor, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadCard(AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.file_download_outlined, color: color.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '১. নমুনা ফাইল ডাউনলোড করুন (১০টি গ্রোসারি আইটেম সহ)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'নমুনা ফাইলে ফরম্যাট ও বাংলা হেডিং দেওয়া আছে। এটি ডাউনলোড করে আপনার পণ্যের তথ্য লিখে আপলোড করতে পারেন।',
            style: TextStyle(fontSize: 12, color: color.textSecondaryColor, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color.primaryColor,
                    side: BorderSide(color: color.primaryColor),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: _isDownloading
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.table_chart_outlined, size: 18),
                  label: Flexible(
                    child: Text(
                      loc.downloadSampleExcel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  onPressed: _isDownloading ? null : () => _downloadTemplate('xlsx'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.teal,
                    side: const BorderSide(color: Colors.teal),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  icon: _isDownloading
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.description_outlined, size: 18),
                  label: Flexible(
                    child: Text(
                      loc.downloadSampleCsv,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  onPressed: _isDownloading ? null : () => _downloadTemplate('csv'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard(AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.upload_file_outlined, color: color.primaryColor, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  '২. ফাইল আপলোড বা টেক্সট পেস্ট করুন',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('ফাইল নির্বাচন (.xlsx / .csv)'),
                selected: _uploadMethodIndex == 0,
                selectedColor: color.primaryColor.withOpacity(0.15),
                onSelected: (val) {
                  if (val) setState(() => _uploadMethodIndex = 0);
                },
              ),
              ChoiceChip(
                label: const Text('CSV পেস্ট করুন'),
                selected: _uploadMethodIndex == 1,
                selectedColor: color.primaryColor.withOpacity(0.15),
                onSelected: (val) {
                  if (val) setState(() => _uploadMethodIndex = 1);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),

          if (_uploadMethodIndex == 0) ...[
            InkWell(
              onTap: _pickFile,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
                decoration: BoxDecoration(
                  color: color.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedFileName != null ? Colors.green : color.borderColor,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFileName != null ? Icons.check_circle_outline : Icons.file_upload_outlined,
                      size: 38,
                      color: _selectedFileName != null ? Colors.green : color.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedFileName ?? loc.chooseFilePrompt,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: _selectedFileName != null ? Colors.green.shade800 : color.textPrimaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedFileSize != null
                          ? 'ফাইলের সাইজ: ${(_selectedFileSize! / 1024).toStringAsFixed(1)} KB'
                          : 'Excel (.xlsx, .xls) অথবা CSV ফাইল সাপোর্ট করে',
                      style: TextStyle(fontSize: 11, color: color.textSecondaryColor),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            TextField(
              controller: _pasteController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: '"পণ্যের নাম","কোড","বারকোড","ক্যাটাগরি","ব্র্যান্ড","ক্রয় মূল্য","বিক্রয় মূল্য","প্রাথমিক স্টক","একক"\n"তীর সয়াবিন তেল ১ লিটার","SOIL-1L","8941100101","ভোজ্য তেল","তীর",175,190,50,"LITER"',
                hintStyle: TextStyle(fontSize: 12, color: color.textSecondaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: color.backgroundColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    final res = _importResult!;
    final total = res['totalRows'] ?? 0;
    final success = res['successCount'] ?? 0;
    final skipped = res['skippedCount'] ?? 0;
    final errors = (res['errors'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
    final names = (res['importedProductNames'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

    final isOk = success > 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOk ? Colors.green.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isOk ? Colors.green.shade300 : Colors.orange.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isOk ? Icons.check_circle : Icons.warning_amber_rounded,
                  color: isOk ? Colors.green.shade700 : Colors.orange.shade800, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ফলাফল সামারি (Upload Summary)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isOk ? Colors.green.shade900 : Colors.orange.shade900),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCol('মোট প্রসেসড', '$total', Colors.black87),
              _buildStatCol('সফলভাবে যোগ', '$success', Colors.green.shade700),
              _buildStatCol('বাদ পড়েছে / ব্যর্থ', '$skipped', skipped > 0 ? Colors.red.shade700 : Colors.grey),
            ],
          ),
          if (names.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('যুক্ত হওয়া পণ্যের নমুনা:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            const SizedBox(height: 4),
            Container(
              constraints: const BoxConstraints(maxHeight: 110),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: names.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('✔ ${names[i]}', style: const TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
          if (errors.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('ত্রুটির তালিকা (Errors):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red.shade800)),
            const SizedBox(height: 4),
            Container(
              constraints: const BoxConstraints(maxHeight: 120),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: errors.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('⚠️ ${errors[i]}', style: TextStyle(fontSize: 12, color: Colors.red.shade800)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCol(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ],
      ),
    );
  }
}

