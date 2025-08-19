import 'package:flutter/material.dart';
import 'dart:async';
import '../constants/app_theme.dart';
import '../services/api_service.dart';
import 'results_screen.dart';

class ProcessingStatusScreen extends StatefulWidget {
  final String jobId;

  const ProcessingStatusScreen({
    super.key,
    required this.jobId,
  });

  @override
  State<ProcessingStatusScreen> createState() => _ProcessingStatusScreenState();
}

class _ProcessingStatusScreenState extends State<ProcessingStatusScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _fadeController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _fadeAnimation;
  
  String _currentStatus = 'Initializing processing...';
  final List<String> _processingSteps = [
    'Initializing processing...',
    'Analyzing video content...',
    'Extracting audio for transcription...',
    'Processing speech recognition...',
    'Identifying entities and relationships...',
    'Generating insights and summary...',
    'Finalizing results...',
  ];
  
  int _currentStepIndex = 0;
  bool _isCompleted = false;
  bool _hasError = false;
  
  final ApiService _apiService = ApiService();
  Timer? _statusCheckTimer;
  Timer? _stepUpdateTimer;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startProcessingSimulation();
    _startStatusChecking();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _fadeController.dispose();
    _statusCheckTimer?.cancel();
    _stepUpdateTimer?.cancel();
    super.dispose();
  }

  void _initializeAnimations() {
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _rotationController.repeat();
    _fadeController.forward();
  }

  void _startProcessingSimulation() {
    _stepUpdateTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_currentStepIndex < _processingSteps.length - 1 && !_isCompleted) {
        setState(() {
          _currentStepIndex++;
          _currentStatus = _processingSteps[_currentStepIndex];
        });
        
        // Trigger fade animation for status change
        _fadeController.reset();
        _fadeController.forward();
      } else {
        timer.cancel();
      }
    });
  }

  void _startStatusChecking() {
    // Poll the result endpoint directly; if it returns 200 with a result, we're done.
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        await _apiService.getVideoResult(widget.jobId);
        timer.cancel();
        _stepUpdateTimer?.cancel();

        if (!mounted) return;
        setState(() {
          _isCompleted = true;
          _currentStatus = 'Processing completed successfully!';
        });

        // Navigate to results screen
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => ResultsScreen(jobId: widget.jobId),
              ),
            );
          }
        });
      } catch (e) {
        // Not ready yet or transient error; keep polling
        debugPrint('Waiting for result: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      softWrap: true,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'We\'re extracting insights from your content',
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                      textAlign: TextAlign.center,
                      softWrap: true,
                    ),

                    const SizedBox(height: 40),

                    // Processing Status Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: AppTheme.cardDecoration,
                      child: Column(
                        children: [
                          // Animated Processing Icon
                          AnimatedBuilder(
                            animation: _rotationAnimation,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _rotationAnimation.value * 2 * 3.14159,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: _hasError
                                        ? AppTheme.errorColor
                                        : _isCompleted
                                            ? AppTheme.successColor
                                            : AppTheme.primaryColor,
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Icon(
                                    _hasError
                                        ? Icons.error_outline_rounded
                                        : _isCompleted
                                            ? Icons.check_rounded
                                            : Icons.sync_rounded,
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // Current Status
                          AnimatedBuilder(
                            animation: _fadeAnimation,
                            builder: (context, child) {
                              return Opacity(
                                opacity: _fadeAnimation.value,
                                child: Text(
                                  _currentStatus,
                                  style: AppTheme.headlineSmall.copyWith(
                                    color: AppTheme.primaryTextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // Progress Steps
                          _buildProgressSteps(),

                          const SizedBox(height: 24),

                          // Progress Bar
                          LinearProgressIndicator(
                            value: (_currentStepIndex + 1) / _processingSteps.length,
                            backgroundColor: AppTheme.dividerColor,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _hasError
                                  ? AppTheme.errorColor
                                  : _isCompleted
                                      ? AppTheme.successColor
                                      : AppTheme.primaryColor,
                            ),
                            minHeight: 8,
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Step ${_currentStepIndex + 1} of ${_processingSteps.length}',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.secondaryTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Info Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.infoColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.infoColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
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
                                'Processing Time',
                                style: AppTheme.titleMedium.copyWith(
                                  color: AppTheme.infoColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Video processing typically takes 2-5 minutes depending on the length and complexity of your content. We\'ll notify you when it\'s ready!',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.infoColor,
                            ),
                            textAlign: TextAlign.center,
                            softWrap: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressSteps() {
    return Column(
      children: _processingSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = index <= _currentStepIndex;
        final isCurrent = index == _currentStepIndex;
        
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              // Step Indicator
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted 
                      ? AppTheme.successColor 
                      : AppTheme.dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: isCompleted 
                    ? Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              
              const SizedBox(width: 16),
              
              // Step Text
              Expanded(
                child: Text(
                  step,
                  style: AppTheme.bodyMedium.copyWith(
                    color: isCompleted 
                        ? AppTheme.primaryTextColor 
                        : AppTheme.secondaryTextColor,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              
              // Current Step Indicator
              if (isCurrent)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
