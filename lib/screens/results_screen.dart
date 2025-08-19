import 'package:flutter/material.dart';
import '../constants/app_theme.dart';
import '../models/video_result.dart';
import '../services/api_service.dart';
import 'document_preview_screen.dart';

class ResultsScreen extends StatefulWidget {
  final String jobId;

  const ResultsScreen({
    super.key,
    required this.jobId,
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  VideoResult? _videoResult;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final result = await _apiService.getVideoResult(widget.jobId);
      
      setState(() {
        _videoResult = result;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = e.toString();
      });
    }
  }

  void _exportResults() {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Export functionality coming soon!'),
        backgroundColor: AppTheme.infoColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _shareResults() {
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

  void _generateDocument() {
    if (_videoResult != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => DocumentPreviewScreen(videoResult: _videoResult!),
        ),
      );
    }
  }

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
                      'Analysis Results',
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
              child: _isLoading
                  ? _buildLoadingState()
                  : _hasError
                      ? _buildErrorState()
                      : _buildResultsContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading your results...',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please wait while we fetch your analysis',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Failed to load results',
              style: AppTheme.headlineSmall.copyWith(
                color: AppTheme.primaryTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.secondaryTextColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadResults,
              style: AppTheme.primaryButtonStyle,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsContent() {
    if (_videoResult == null) return const SizedBox.shrink();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Analysis Complete!',
            style: AppTheme.displaySmall.copyWith(
              color: AppTheme.primaryTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'We\'ve extracted ${_videoResult!.summary.totalEntities} entities from your video',
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.secondaryTextColor,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Summary Card
          _buildSummaryCard(),
          
          const SizedBox(height: 24),
          
          // Transcription Card
          _buildTranscriptionCard(),
          
          const SizedBox(height: 24),
          
          // Entities Section
          _buildEntitiesSection(),
          
          const SizedBox(height: 32),
          
          // Action Buttons
          _buildActionButtons(),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insights_rounded,
                color: AppTheme.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Summary',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            _videoResult!.summary.summary,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _videoResult!.summary.entityTypesFound.map((type) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.primaryColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  type,
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.translate_rounded,
                color: AppTheme.secondaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Transcription',
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            _videoResult!.transcription.text,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.primaryTextColor,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              _buildTranscriptionInfo(
                'Language',
                _videoResult!.transcription.language.toUpperCase(),
                Icons.language_rounded,
              ),
              const SizedBox(width: 24),
              _buildTranscriptionInfo(
                'Duration',
                '${_videoResult!.transcription.duration.toStringAsFixed(1)}s',
                Icons.timer_rounded,
              ),
              const SizedBox(height: 24),
              _buildTranscriptionInfo(
                'Confidence',
                '${(_videoResult!.transcription.confidence * 100).toInt()}%',
                Icons.verified_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTranscriptionInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppTheme.secondaryColor,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.titleMedium.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.secondaryTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildEntitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Extracted Entities',
          style: AppTheme.headlineSmall.copyWith(
            color: AppTheme.primaryTextColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        
        const SizedBox(height: 16),
        
        ..._videoResult!.summary.keyEntities.entries.map((entry) {
          final entityType = entry.key;
          final entities = entry.value;
          
          if (entities.isEmpty) return const SizedBox.shrink();
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: _buildEntityCategory(entityType, entities),
          );
        }),
      ],
    );
  }

  Widget _buildEntityCategory(String category, List<Entity> entities) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getEntityIcon(category),
                color: _getEntityColor(category),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                category,
                style: AppTheme.titleLarge.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${entities.length}',
                style: AppTheme.titleMedium.copyWith(
                  color: AppTheme.secondaryTextColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          ...entities.map((entity) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _getEntityColor(category),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entity.text,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.primaryTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (entity.context.isNotEmpty)
                        Text(
                          entity.context,
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.secondaryTextColor,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getEntityColor(category).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(entity.confidence * 100).toInt()}%',
                    style: AppTheme.labelSmall.copyWith(
                      color: _getEntityColor(category),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  IconData _getEntityIcon(String category) {
    switch (category) {
      case 'PERSON':
        return Icons.person_rounded;
      case 'LOCATION':
      case 'CITY':
      case 'STATE':
        return Icons.location_on_rounded;
      case 'ORGANIZATION':
        return Icons.business_rounded;
      case 'DATE':
        return Icons.calendar_today_rounded;
      case 'MONEY':
        return Icons.attach_money_rounded;
      case 'PHONE':
        return Icons.phone_rounded;
      case 'EMAIL':
        return Icons.email_rounded;
      case 'PERCENT':
        return Icons.percent_rounded;
      case 'EVENT':
        return Icons.event_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  Color _getEntityColor(String category) {
    switch (category) {
      case 'PERSON':
        return AppTheme.primaryColor;
      case 'LOCATION':
      case 'CITY':
      case 'STATE':
        return AppTheme.secondaryColor;
      case 'ORGANIZATION':
        return AppTheme.warningColor;
      case 'DATE':
        return AppTheme.infoColor;
      case 'MONEY':
        return AppTheme.successColor;
      case 'PHONE':
        return AppTheme.accentColor;
      case 'EMAIL':
        return AppTheme.primaryVariant;
      case 'PERCENT':
        return AppTheme.secondaryColor;
      case 'EVENT':
        return AppTheme.warningColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Generate Document Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _generateDocument,
            style: AppTheme.primaryButtonStyle,
            icon: const Icon(Icons.description_rounded),
            label: const Text('Generate Document'),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Secondary Actions Row
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _exportResults,
                style: AppTheme.outlineButtonStyle,
                icon: const Icon(Icons.download_rounded),
                label: const Text('Export'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _shareResults,
                style: AppTheme.outlineButtonStyle,
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
