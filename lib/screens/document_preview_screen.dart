import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/app_theme.dart';
import '../models/video_result.dart';

class DocumentPreviewScreen extends StatefulWidget {
  final VideoResult videoResult;

  const DocumentPreviewScreen({
    super.key,
    required this.videoResult,
  });

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  bool _isFinalized = false;
  String _selectedDocumentType = 'Rental Agreement';

  // Editable fields prefilled from extracted entities
  late final TextEditingController _dateCtrl;
  late final TextEditingController _personCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _purposeCtrl;
  late final TextEditingController _amountCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;

  final List<String> _documentTypes = [
    'Rental Agreement',
    'Non-Disclosure Agreement (NDA)',
    'Employment Contract',
    'Service Agreement',
    'Partnership Agreement',
    'Consulting Agreement',
  ];

  @override
  void initState() {
    super.initState();
    _dateCtrl = TextEditingController(text: _getExtractedValue('DATE', ''));
    _personCtrl = TextEditingController(text: _getExtractedValue('PERSON', ''));
    _locationCtrl = TextEditingController(text: _getExtractedValue('LOCATION', ''));
    _purposeCtrl = TextEditingController(text: _getExtractedValue('EVENT', ''));
    _amountCtrl = TextEditingController(text: _getExtractedValue('MONEY', ''));
    _phoneCtrl = TextEditingController(text: _getExtractedValue('PHONE', ''));
    _emailCtrl = TextEditingController(text: _getExtractedValue('EMAIL', ''));
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _personCtrl.dispose();
    _locationCtrl.dispose();
    _purposeCtrl.dispose();
    _amountCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.backgroundColor,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(Icons.arrow_back_ios, color: AppTheme.primaryTextColor),
        ),
        centerTitle: true,
        title: Text(
          'Document Preview',
          style: AppTheme.headlineMedium.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isFinalized) ...[
                  Text(
                    'Document Type',
                    style: AppTheme.titleLarge.copyWith(
                      color: AppTheme.primaryTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedDocumentType,
                    decoration: AppTheme.inputDecoration.copyWith(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items: _documentTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDocumentType = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  _buildEditableFields(),
                  const SizedBox(height: 24),
                ],
                Container(
                  width: double.infinity,
                  decoration: AppTheme.cardDecoration,
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.05),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.description_rounded,
                              color: AppTheme.primaryColor,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedDocumentType,
                                    style: AppTheme.titleLarge.copyWith(
                                      color: AppTheme.primaryTextColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Generated from video analysis',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_isFinalized)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.successColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'FINALIZED',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: _buildDocumentContent(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Bottom padding so last content isn't hidden behind bottom bar
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  Widget _buildDocumentContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Document Title
        Text(
          _selectedDocumentType.toUpperCase(),
          style: AppTheme.displaySmall.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 32),
        
        // Document Body
        _buildDocumentSection(
          'This agreement is made on',
          _dateCtrl.text.isNotEmpty ? _dateCtrl.text : 'the date specified below',
          'between',
          _personCtrl.text.isNotEmpty ? _personCtrl.text : 'the person specified below',
          'residing at',
          _locationCtrl.text.isNotEmpty ? _locationCtrl.text : 'the address specified below',
        ),
        
        const SizedBox(height: 24),
        
        _buildDocumentSection(
          'For the purpose of',
          _purposeCtrl.text.isNotEmpty ? _purposeCtrl.text : 'the purpose specified below',
          'and in consideration of',
          _amountCtrl.text.isNotEmpty ? _amountCtrl.text : 'the amount specified below',
          'as agreed upon by both parties.',
        ),
        
        const SizedBox(height: 24),
        
        _buildDocumentSection(
          'The parties agree to the following terms and conditions:',
        ),
        
        const SizedBox(height: 24),
        
        // Terms and Conditions
        _buildTermsSection(),
        
        const SizedBox(height: 32),
        
        // Signature Section
        _buildSignatureSection(),
        
        const SizedBox(height: 24),
        
        // Generated Info
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.infoColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.infoColor.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.infoColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Auto-generated Information',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.infoColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'This document was automatically generated using AI analysis of your video content. All highlighted fields were extracted from your video and should be reviewed for accuracy before finalizing.',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.infoColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentSection(String text, [String? highlight1, String? highlight2, String? highlight3, String? highlight4, String? highlight5]) {
    return RichText(
      text: TextSpan(
        style: AppTheme.bodyLarge.copyWith(
          color: AppTheme.primaryTextColor,
          height: 1.6,
        ),
        children: [
          TextSpan(text: text),
          if (highlight1 != null) ...[
            const TextSpan(text: ' '),
            TextSpan(
              text: highlight1,
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
              ),
            ),
          ],
          if (highlight2 != null) ...[
            const TextSpan(text: ' '),
            TextSpan(text: highlight2),
          ],
          if (highlight3 != null) ...[
            const TextSpan(text: ' '),
            TextSpan(
              text: highlight3,
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.secondaryColor,
                fontWeight: FontWeight.w600,
                backgroundColor: AppTheme.secondaryColor.withValues(alpha: 0.1),
              ),
            ),
          ],
          if (highlight4 != null) ...[
            const TextSpan(text: ' '),
            TextSpan(text: highlight4),
          ],
          if (highlight5 != null) ...[
            const TextSpan(text: ' '),
            TextSpan(
              text: highlight5,
              style: AppTheme.bodyLarge.copyWith(
                color: AppTheme.warningColor,
                fontWeight: FontWeight.w600,
                backgroundColor: AppTheme.warningColor.withValues(alpha: 0.1),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTermsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '1. Duration:',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'This agreement shall commence on the date of signing and continue for the duration specified in the video content.',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Text(
          '2. Responsibilities:',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Both parties agree to fulfill their obligations as outlined in the video content and any additional terms agreed upon.',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        
        const SizedBox(height: 16),
        
        Text(
          '3. Contact Information:',
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'For any queries regarding this agreement, please contact:',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Phone: ${_phoneCtrl.text.isNotEmpty ? _phoneCtrl.text : 'Not specified'}',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        Text(
          'Email: ${_emailCtrl.text.isNotEmpty ? _emailCtrl.text : 'Not specified'}',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildSignatureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 24),
        
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date:',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _dateCtrl.text.isNotEmpty ? _dateCtrl.text : 'Date to be filled',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.primaryTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Signature:',
                    style: AppTheme.titleMedium.copyWith(
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppTheme.borderColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        '_________________',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getExtractedValue(String entityType, String defaultValue) {
    final entities = widget.videoResult.entities
        .where((entity) => entity.type == entityType)
        .toList();
    
    if (entities.isNotEmpty) {
      return entities.first.text;
    }
    
    // Try to find in summary key entities
    final summaryEntities = widget.videoResult.summary.keyEntities[entityType];
    if (summaryEntities != null && summaryEntities.isNotEmpty) {
      return summaryEntities.first.text;
    }
    
    return defaultValue;
  }

  void _finalizeDocument() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finalize Document'),
        content: const Text(
          'Are you sure you want to finalize this document? Once finalized, it cannot be edited.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _isFinalized = true;
              });
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Document finalized successfully!'),
                  backgroundColor: AppTheme.successColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            style: AppTheme.primaryButtonStyle,
            child: const Text('Finalize'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isFinalized) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _finalizeDocument,
                  style: AppTheme.primaryButtonStyle,
                  icon: const Icon(Icons.lock_rounded),
                  label: const Text('Confirm & Finalize'),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: _isFinalized
                      ? ElevatedButton.icon(
                          onPressed: _downloadDocument,
                          style: AppTheme.primaryButtonStyle,
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Download PDF'),
                        )
                      : OutlinedButton.icon(
                          onPressed: _downloadDocument,
                          style: AppTheme.outlineButtonStyle,
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('Download PDF'),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareDocument,
                    style: AppTheme.outlineButtonStyle,
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _downloadDocument() async {
    try {
      final bytes = await _generatePdfBytes();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final tempDir = await getTemporaryDirectory();
      final tempPath = '${tempDir.path}/Rental_Agreement_$timestamp.pdf';
      final tempFile = File(tempPath);
      await tempFile.writeAsBytes(bytes, flush: true);

      final params = SaveFileDialogParams(
        sourceFilePath: tempPath,
        fileName: 'Rental_Agreement_$timestamp.pdf',
      );
      final savedPath = await FlutterFileDialog.saveFile(params: params);

      if (!mounted) return;
      if (savedPath != null && savedPath.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved PDF to: $savedPath'),
            backgroundColor: AppTheme.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Save cancelled'),
            backgroundColor: AppTheme.warningColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save PDF: $e'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _shareDocument() async {
    try {
      final bytes = await _generatePdfBytes();
      final tempDir = await getTemporaryDirectory();
      final path = '${tempDir.path}/Rental_Agreement.pdf';
      final file = File(path);
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(path)], text: 'Rental Agreement');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share PDF: $e'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  // Editable fields section
  Widget _buildEditableFields() {
    return Container(
      width: double.infinity,
      decoration: AppTheme.cardDecoration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review & Edit Extracted Fields',
            style: AppTheme.titleMedium.copyWith(
              color: AppTheme.primaryTextColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildField('Agreement Date', _dateCtrl, hint: 'e.g., 10 Oct 2025')),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Party Name', _personCtrl, hint: 'e.g., John Doe')),
            ],
          ),
          const SizedBox(height: 12),
          _buildField('Address', _locationCtrl, hint: 'Full address'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildField('Purpose', _purposeCtrl, hint: 'e.g., Residential Tenancy')),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Rent / Consideration', _amountCtrl, hint: 'e.g., ₹25,000 per month')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildField('Phone', _phoneCtrl, keyboardType: TextInputType.phone, hint: 'e.g., +91 98765 43210')),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Email', _emailCtrl, keyboardType: TextInputType.emailAddress, hint: 'e.g., name@example.com')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {TextInputType? keyboardType, String? hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelMedium.copyWith(color: AppTheme.secondaryTextColor),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: AppTheme.inputDecoration.copyWith(hintText: hint),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  // PDF generation
  Future<Uint8List> _generatePdfBytes() async {
    final pdf = pw.Document();

    final primary = PdfColors.blue800;
    final textColor = PdfColors.black;

    final titleStyle = pw.TextStyle(
      color: primary,
      fontSize: 22,
      fontWeight: pw.FontWeight.bold,
    );
    final sectionTitleStyle = pw.TextStyle(
      color: primary,
      fontSize: 14,
      fontWeight: pw.FontWeight.bold,
    );
    final bodyStyle = pw.TextStyle(color: textColor, fontSize: 11, lineSpacing: 3);

    final date = _dateCtrl.text;
    final person = _personCtrl.text;
    final address = _locationCtrl.text;
    final purpose = _purposeCtrl.text;
    final amount = _amountCtrl.text;
    final phone = _phoneCtrl.text;
    final email = _emailCtrl.text;

    pw.Widget separator() => pw.Divider(color: PdfColors.grey);

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Center(child: pw.Text('RENTAL AGREEMENT', style: titleStyle)),
          pw.SizedBox(height: 6),
          separator(),
          pw.SizedBox(height: 8),

          pw.Text('Agreement Details', style: sectionTitleStyle),
          pw.SizedBox(height: 6),
          pw.Bullet(text: 'Date: $date', style: bodyStyle),
          pw.Bullet(text: 'Parties: $person', style: bodyStyle),
          pw.Bullet(text: 'Address: $address', style: bodyStyle),
          pw.Bullet(text: 'Purpose: $purpose', style: bodyStyle),
          pw.Bullet(text: 'Rent/Consideration: $amount', style: bodyStyle),

          pw.SizedBox(height: 16),
          pw.Text('Terms & Conditions', style: sectionTitleStyle),
          pw.SizedBox(height: 6),
          pw.Paragraph(
            text: '1. Duration: This agreement shall commence on the date of signing and continue for the duration mutually agreed by both parties.',
            style: bodyStyle,
          ),
          pw.Paragraph(
            text: '2. Rent & Payment: The tenant agrees to pay the rent on time as specified. Any delay may attract penalties as agreed in writing.',
            style: bodyStyle,
          ),
          pw.Paragraph(
            text: '3. Maintenance: The tenant shall keep the property in good condition and report damages promptly. Normal wear and tear is acceptable.',
            style: bodyStyle,
          ),
          pw.Paragraph(
            text: '4. Termination: Either party may terminate this agreement per the notice period specified in the mutual agreement.',
            style: bodyStyle,
          ),
          pw.Paragraph(
            text: '5. Contact: Phone: $phone  |  Email: $email',
            style: bodyStyle,
          ),

          pw.SizedBox(height: 24),
          pw.Text('Signatures', style: sectionTitleStyle),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Column(children: [
                  pw.Container(height: 1, color: PdfColors.grey, margin: const pw.EdgeInsets.symmetric(vertical: 12)),
                  pw.Text('Landlord/Owner', style: bodyStyle),
                ]),
              ),
              pw.SizedBox(width: 24),
              pw.Expanded(
                child: pw.Column(children: [
                  pw.Container(height: 1, color: PdfColors.grey, margin: const pw.EdgeInsets.symmetric(vertical: 12)),
                  pw.Text('Tenant', style: bodyStyle),
                ]),
              ),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }
}
