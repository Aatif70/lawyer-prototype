import 'package:flutter/material.dart';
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

  final List<String> _documentTypes = [
    'Rental Agreement',
    'Non-Disclosure Agreement (NDA)',
    'Employment Contract',
    'Service Agreement',
    'Partnership Agreement',
    'Consulting Agreement',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: AppTheme.primaryTextColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Document Preview',
                      style: AppTheme.headlineMedium.copyWith(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48), // Balance the back button
                ],
              ),
            ),
            
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Document Type Selector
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
                    ],
                    
                    // Document Preview
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: AppTheme.cardDecoration,
                        child: Column(
                          children: [
                            // Document Header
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
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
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
                            
                            // Document Content
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(20),
                                child: _buildDocumentContent(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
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
                      
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _downloadDocument,
                              style: AppTheme.outlineButtonStyle,
                              icon: const Icon(Icons.download_rounded),
                              label: const Text('Download PDF'),
                            ),
                          ),
                          const SizedBox(width: 16),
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
                    ] else ...[
                      // Finalized state actions
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _downloadDocument,
                              style: AppTheme.primaryButtonStyle,
                              icon: const Icon(Icons.download_rounded),
                              label: const Text('Download PDF'),
                            ),
                          ),
                          const SizedBox(width: 16),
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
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
          _getExtractedValue('DATE', 'the date specified below'),
          'between',
          _getExtractedValue('PERSON', 'the person specified below'),
          'residing at',
          _getExtractedValue('LOCATION', 'the address specified below'),
        ),
        
        const SizedBox(height: 24),
        
        _buildDocumentSection(
          'For the purpose of',
          _getExtractedValue('EVENT', 'the purpose specified below'),
          'and in consideration of',
          _getExtractedValue('MONEY', 'the amount specified below'),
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
          'Phone: ${_getExtractedValue('PHONE', 'Not specified')}',
          style: AppTheme.bodyMedium.copyWith(
            color: AppTheme.primaryTextColor,
          ),
        ),
        Text(
          'Email: ${_getExtractedValue('EMAIL', 'Not specified')}',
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
                    _getExtractedValue('DATE', 'Date to be filled'),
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

  void _downloadDocument() {
    // TODO: Implement PDF download functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Download functionality coming soon!'),
        backgroundColor: AppTheme.infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _shareDocument() {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Share functionality coming soon!'),
        backgroundColor: AppTheme.infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
