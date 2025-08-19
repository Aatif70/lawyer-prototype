import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../constants/app_theme.dart';
import '../data/recording_script.dart';
import 'upload_progress_screen.dart';

class VideoRecordingScreen extends StatefulWidget {
  const VideoRecordingScreen({super.key});

  @override
  State<VideoRecordingScreen> createState() => _VideoRecordingScreenState();
}

class _VideoRecordingScreenState extends State<VideoRecordingScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isRecording = false;
  bool _isCameraPermissionGranted = false;
  bool _isPermanentlyDenied = false;
  
  int _currentScriptIndex = 0;
  String _description = '';
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _descriptionController.text = _description;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _cameraController?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    // Request camera and microphone permissions
    final statuses = await [Permission.camera, Permission.microphone].request();
    final cameraStatus = statuses[Permission.camera];
    final micStatus = statuses[Permission.microphone];

    final cameraGranted = cameraStatus?.isGranted ?? false;
    final micGranted = micStatus?.isGranted ?? false;

    setState(() {
      _isPermanentlyDenied = cameraStatus?.isPermanentlyDenied == true || micStatus?.isPermanentlyDenied == true;
    });

    if (cameraGranted && micGranted) {
      setState(() {
        _isCameraPermissionGranted = true;
      });
      
      // Get available cameras and select front-facing camera
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        final CameraDescription selectedCamera = _cameras!
            .firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras!.first,
            );

        // Target 1080p (veryHigh). Exact FPS control requires newer camera APIs; we'll prepare for
        // video recording to allow the platform to use the highest available frame rate.
        _cameraController = CameraController(
          selectedCamera,
          ResolutionPreset.medium,
          enableAudio: true,
        );
        
        try {
          await _cameraController!.initialize();
          // Hint the platform to configure for video recording (can improve achievable fps)
          await _cameraController!.prepareForVideoRecording();
          if (mounted) {
            setState(() {
              _isInitialized = true;
            });
          }
        } catch (e) {
          _showErrorSnackBar('Failed to initialize camera: $e');
        }
      }
    } else {
      setState(() {
        _isCameraPermissionGranted = false;
      });
      _showErrorSnackBar('Camera and microphone permissions are required to record video');
    }
  }

  Future<void> _openAppSettings() async {
    final opened = await openAppSettings();
    if (!opened) {
      _showErrorSnackBar('Unable to open app settings');
    }
  }

  Future<void> _requestPermissionsAgain() async {
    await _initializeCamera();
  }

  Future<void> _startRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      await _cameraController!.startVideoRecording();
      setState(() {
        _isRecording = true;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to start recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final XFile videoFile = await _cameraController!.stopVideoRecording();
      setState(() {
        _isRecording = false;
      });
      
      // Convert XFile to File
      final File file = File(videoFile.path);
      
      // Navigate to upload progress screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => UploadProgressScreen(
              videoFile: file,
              description: _descriptionController.text.isNotEmpty 
                  ? _descriptionController.text 
                  : 'Video recorded with guided script',
            ),
          ),
        );
      }
    } catch (e) {
      _showErrorSnackBar('Failed to stop recording: $e');
    }
  }

  void _nextScriptLine() {
    if (_currentScriptIndex < RecordingScript.getTotalLines() - 1) {
      setState(() {
        _currentScriptIndex++;
      });
    }
  }

  void _previousScriptLine() {
    if (_currentScriptIndex > 0) {
      setState(() {
        _currentScriptIndex--;
      });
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
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      'Record Video',
                      style: AppTheme.headlineMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48), // Balance the back button
                ],
              ),
            ),
            
            // Script Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              child: Column(
                children: [
                  Text(
                    'Script Line ${_currentScriptIndex + 1} of ${RecordingScript.getTotalLines()}',
                    style: AppTheme.labelMedium.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    RecordingScript.getScriptLine(_currentScriptIndex),
                    style: AppTheme.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  
                  // Script Navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: _currentScriptIndex > 0 ? _previousScriptLine : null,
                        icon: Icon(
                          Icons.skip_previous_rounded,
                          color: _currentScriptIndex > 0 
                              ? AppTheme.primaryColor 
                              : AppTheme.disabledTextColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_currentScriptIndex + 1}/${RecordingScript.getTotalLines()}',
                          style: AppTheme.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _currentScriptIndex < RecordingScript.getTotalLines() - 1 
                            ? _nextScriptLine 
                            : null,
                        icon: Icon(
                          Icons.skip_next_rounded,
                          color: _currentScriptIndex < RecordingScript.getTotalLines() - 1 
                              ? AppTheme.primaryColor 
                              : AppTheme.disabledTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Camera Preview or Permissions UI
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isRecording ? AppTheme.accentColor : Colors.white24,
                    width: _isRecording ? 3 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildCameraPreview(),
              ),
            ),
            
            // Description Input
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black,
              child: TextField(
                controller: _descriptionController,
                style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Add a description for your video (optional)',
                  hintStyle: AppTheme.bodyMedium.copyWith(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _description = value;
                  });
                },
              ),
            ),
            
            // Recording Controls
            Container(
              padding: const EdgeInsets.all(24),
              color: Colors.black,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Next Script Button
                  if (!_isRecording)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentScriptIndex < RecordingScript.getTotalLines() - 1 
                            ? _nextScriptLine 
                            : null,
                        icon: const Icon(Icons.skip_next_rounded),
                        label: const Text('Next'),
                        style: AppTheme.outlineButtonStyle.copyWith(
                          foregroundColor: WidgetStateProperty.all(Colors.white),
                          side: WidgetStateProperty.all(
                            BorderSide(color: Colors.white24),
                          ),
                        ),
                      ),
                    ),
                  
                  if (!_isRecording) const SizedBox(width: 16),
                  
                  // Record/Stop Button
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isInitialized
                          ? (_isRecording ? _stopRecording : _startRecording)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isRecording ? AppTheme.accentColor : AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 20),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isRecording ? Icons.stop_rounded : Icons.fiber_manual_record_rounded,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isRecording ? 'Stop' : 'Record',
                            style: AppTheme.labelLarge.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (!_isCameraPermissionGranted) {
      return Container(
        color: Colors.grey[900],
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 64,
                color: Colors.grey[600],
              ),
              const SizedBox(height: 16),
              Text(
                _isPermanentlyDenied ? 'Permissions permanently denied' : 'Camera & Microphone permissions required',
                style: AppTheme.bodyLarge.copyWith(color: Colors.grey[300]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _isPermanentlyDenied 
                  ? 'Please enable permissions from Settings to continue recording.'
                  : 'Please grant permissions to record video with audio.',
                style: AppTheme.bodySmall.copyWith(color: Colors.grey[500]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isPermanentlyDenied)
                    OutlinedButton(
                      onPressed: _openAppSettings,
                      style: AppTheme.outlineButtonStyle.copyWith(
                        foregroundColor: WidgetStateProperty.all(Colors.white),
                        side: WidgetStateProperty.all(
                          const BorderSide(color: Colors.white54),
                        ),
                      ),
                      child: const Text('Open Settings'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _requestPermissionsAgain,
                      style: AppTheme.primaryButtonStyle,
                      child: const Text('Grant Permissions'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized || _cameraController == null) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      );
    }

    // Maintain correct portrait ratio and fill the container without stretching
    // In portrait, the camera plugin reports a landscape aspect ratio (> 1),
    // so we invert it to keep the preview upright.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!_cameraController!.value.isInitialized) {
          return const SizedBox.shrink();
        }

        final double cameraAspect = _cameraController!.value.aspectRatio;
        final double screenAspect = constraints.maxWidth / constraints.maxHeight;

        double scale = cameraAspect / screenAspect;
        if (scale < 1) scale = 1 / scale;

        return Transform.scale(
          scale: scale,
          child: Center(
            child: CameraPreview(_cameraController!),
          ),
        );
      },
    );

  }
}
