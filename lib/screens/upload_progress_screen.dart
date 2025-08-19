import 'package:flutter/material.dart';
import 'dart:io';
import '../constants/app_theme.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'processing_status_screen.dart';

class UploadProgressScreen extends StatefulWidget {
  final File videoFile;
  final String description;

  const UploadProgressScreen({
    super.key,
    required this.videoFile,
    required this.description,
  });

  @override
  State<UploadProgressScreen> createState() => _UploadProgressScreenState();
}

class _UploadProgressScreenState extends State<UploadProgressScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  
  double _uploadProgress = 0.0;
  String _currentStatus = 'Preparing upload...';
  bool _isUploading = true;
  bool _isProcessing = false;
  bool _isCompleted = false;
  bool _isCancelled = false;
  
  final ApiService _apiService = ApiService();
  String? _jobId;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startUpload();
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _initializeAnimations() {
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.elasticOut,
    ));

    _pulseController.repeat(reverse: true);
  }

  Future<void> _startUpload() async {
    try {
      setState(() {
        _currentStatus = 'Uploading video...';
        _isUploading = true;
      });

      // Simulate upload progress
      for (int i = 0; i <= 100; i += 5) {
        if (_isCancelled) return;
        
        await Future.delayed(const Duration(milliseconds: 100));
        setState(() {
          _uploadProgress = i / 100;
        });
      }

      // Start actual upload
      setState(() {
        _currentStatus = 'Connecting to server...';
      });

      final response = await _apiService.uploadVideo(
        videoFile: widget.videoFile,
        description: widget.description,
      );

      _jobId = response.jobId;
      await StorageService.saveJobId(response.jobId);
      await StorageService.saveUserDescription(widget.description);
      await StorageService.saveLastUploadTime(DateTime.now());

      if (_isCancelled) return;

      setState(() {
        _isUploading = false;
        _isProcessing = true;
        _currentStatus = 'Video uploaded successfully! Processing...';
      });

      // Start processing progress
      _startProcessingProgress();

    } catch (e) {
      if (!_isCancelled) {
        _showErrorSnackBar('Upload failed: $e');
      }
    }
  }

  void _startProcessingProgress() {
    _progressController.forward();
    
    // Simulate processing progress
    Future.delayed(const Duration(seconds: 2), () {
      if (_isCancelled) return;
      
      setState(() {
        _currentStatus = 'Analyzing video content...';
      });
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (_isCancelled) return;
      
      setState(() {
        _currentStatus = 'Extracting entities...';
      });
    });

    Future.delayed(const Duration(seconds: 6), () {
      if (_isCancelled) return;
      
      setState(() {
        _currentStatus = 'Generating insights...';
      });
    });

    Future.delayed(const Duration(seconds: 8), () {
      if (_isCancelled) return;
      
      setState(() {
        _isCompleted = true;
        _currentStatus = 'Processing completed!';
      });
      
      // Navigate to processing status screen
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && !_isCancelled) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => ProcessingStatusScreen(jobId: _jobId!),
            ),
          );
        }
      });
    });
  }

  Future<void> _cancelProcessing() async {
    if (_jobId != null) {
      try {
        await _apiService.cancelJob(_jobId!);
        await StorageService.clearJobId();
      } catch (e) {
        // Ignore errors when cancelling
      }
    }

    setState(() {
      _isCancelled = true;
    });

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // Header
              Text(
                'Processing Your Video',
                style: AppTheme.displayMedium.copyWith(
                  color: AppTheme.primaryTextColor,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'We\'re analyzing your video to extract insights',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.secondaryTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 60),
              
              // Progress Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: AppTheme.cardDecoration,
                child: Column(
                  children: [
                    // Status Icon
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: _isCompleted 
                                  ? AppTheme.successColor 
                                  : AppTheme.primaryColor,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Icon(
                              _isCompleted 
                                  ? Icons.check_rounded
                                  : Icons.cloud_upload_rounded,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Status Text
                    Text(
                      _currentStatus,
                      style: AppTheme.headlineSmall.copyWith(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Upload Progress
                    if (_isUploading) ...[
                      _buildProgressSection(
                        title: 'Upload Progress',
                        progress: _uploadProgress,
                        color: AppTheme.primaryColor,
                      ),
                    ],
                    
                    // Processing Progress
                    if (_isProcessing) ...[
                      const SizedBox(height: 24),
                      _buildProgressSection(
                        title: 'Processing Progress',
                        progress: _progressAnimation.value,
                        color: AppTheme.secondaryColor,
                      ),
                    ],
                    
                    const SizedBox(height: 32),
                    
                    // Progress Bar
                    LinearProgressIndicator(
                      value: _isUploading 
                          ? _uploadProgress 
                          : _isProcessing 
                              ? _progressAnimation.value 
                              : 1.0,
                      backgroundColor: AppTheme.dividerColor,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isCompleted 
                            ? AppTheme.successColor 
                            : _isUploading 
                                ? AppTheme.primaryColor 
                                : AppTheme.secondaryColor,
                      ),
                      minHeight: 8,
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Cancel Button
              if (!_isCompleted && !_isCancelled)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _cancelProcessing,
                    style: AppTheme.outlineButtonStyle.copyWith(
                      foregroundColor: WidgetStateProperty.all(AppTheme.errorColor),
                      side: WidgetStateProperty.all(
                        BorderSide(color: AppTheme.errorColor),
                      ),
                    ),
                    child: const Text('Cancel Processing'),
                  ),
                ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection({
    required String title,
    required double progress,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTheme.titleMedium.copyWith(
                color: AppTheme.secondaryTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: AppTheme.titleMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: color.withValues(alpha: 0.2),
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 6,
        ),
      ],
    );
  }
}
