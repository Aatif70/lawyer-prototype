import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:video_player/video_player.dart';
import '../constants/app_theme.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'upload_progress_screen.dart';

class FileUploadScreen extends StatefulWidget {
  const FileUploadScreen({super.key});

  @override
  State<FileUploadScreen> createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  File? _selectedVideo;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  String _description = '';
  final TextEditingController _descriptionController = TextEditingController();
  bool _isUploading = false;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _descriptionController.text = _description;
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowMultiple: false,
        allowedExtensions: ['mp4', 'avi', 'mov', 'mkv', 'wmv', 'flv'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        setState(() {
          _selectedVideo = file;
        });
        
        // Initialize video player
        await _initializeVideoPlayer(file);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick video: $e');
    }
  }

  Future<void> _initializeVideoPlayer(File file) async {
    _videoController?.dispose();
    
    _videoController = VideoPlayerController.file(file);
    
    try {
      await _videoController!.initialize();
      setState(() {
        _isVideoInitialized = true;
      });
    } catch (e) {
      _showErrorSnackBar('Failed to initialize video player: $e');
    }
  }

  Future<void> _uploadVideo() async {
    if (_selectedVideo == null) {
      _showErrorSnackBar('Please select a video first');
      return;
    }

    if (_descriptionController.text.trim().isEmpty) {
      _showErrorSnackBar('Please add a description for your video');
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final response = await _apiService.uploadVideo(
        videoFile: _selectedVideo!,
        description: _descriptionController.text.trim(),
      );

      // Save job ID and description
      await StorageService.saveJobId(response.jobId);
      await StorageService.saveUserDescription(_descriptionController.text.trim());
      await StorageService.saveLastUploadTime(DateTime.now());

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => UploadProgressScreen(
              videoFile: _selectedVideo!,
              description: _descriptionController.text.trim(),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });
      _showErrorSnackBar('Upload failed: $e');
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

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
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
                      'Upload Video',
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
                    // Header
                    // Text(
                    //   'Select your video',
                    //   style: AppTheme.headlineLarge.copyWith(
                    //     color: AppTheme.primaryTextColor,
                    //     fontWeight: FontWeight.w700,
                    //   ),
                    // ),
                    
                    const SizedBox(height: 8),
                    
                    // Text(
                    //   'Choose a video file from your device to upload and process',
                    //   style: AppTheme.bodyLarge.copyWith(
                    //     color: AppTheme.secondaryTextColor,
                    //   ),
                    // ),
                    
                    const SizedBox(height: 32),
                    
                    // Video Selection Area
                    if (_selectedVideo == null)
                      _buildVideoSelectionArea()
                    else
                      _buildVideoPreview(),
                    
                    const SizedBox(height: 32),
                    
                    // Description Input
                    Text(
                      'Description',
                      style: AppTheme.titleLarge.copyWith(
                        color: AppTheme.primaryTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    TextField(
                      controller: _descriptionController,
                      style: AppTheme.bodyMedium,
                      decoration: AppTheme.inputDecoration.copyWith(
                        hintText: 'Describe what this video is about...',
                        hintStyle: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.disabledTextColor,
                        ),
                      ),
                      maxLines: 3,
                      onChanged: (value) {
                        setState(() {
                          _description = value;
                        });
                      },
                    ),
                    
                    const Spacer(),
                    
                    // Upload Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _selectedVideo != null && !_isUploading
                            ? _uploadVideo
                            : null,
                        style: AppTheme.primaryButtonStyle.copyWith(
                          backgroundColor: WidgetStateProperty.all(
                            _selectedVideo != null && !_isUploading
                                ? AppTheme.primaryColor
                                : AppTheme.disabledTextColor,
                          ),
                        ),
                        child: _isUploading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text('Uploading...'),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.upload_rounded),
                                  const SizedBox(width: 8),
                                  const Text('Upload Video'),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSelectionArea() {
    return GestureDetector(
      onTap: _pickVideo,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.borderColor,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _pickVideo,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.video_library_rounded,
                    size: 40,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tap to select video',
                  style: AppTheme.titleLarge.copyWith(
                    color: AppTheme.primaryTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'MP4, AVI, MOV, MKV, WMV, FLV',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVideoPreview() {
    return Container(
      width: double.infinity,
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video Preview
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              color: Colors.black,
            ),
            clipBehavior: Clip.antiAlias,
            child: _isVideoInitialized && _videoController != null
                ? Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoPlayer(_videoController!),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                        ),
                        child: IconButton(
                          onPressed: () {
                            if (_videoController!.value.isPlaying) {
                              _videoController!.pause();
                            } else {
                              _videoController!.play();
                            }
                            setState(() {});
                          },
                          icon: Icon(
                            _videoController!.value.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 48,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  )
                : const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
          ),
          
          // Video Info
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.video_file_rounded,
                      color: AppTheme.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _selectedVideo?.path.split('/').last ?? 'Unknown file',
                        style: AppTheme.titleMedium.copyWith(
                          color: AppTheme.primaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.secondaryTextColor,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'File size: ${_formatFileSize(_selectedVideo?.lengthSync() ?? 0)}',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.secondaryTextColor,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Change Video Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickVideo,
                    icon: const Icon(Icons.change_circle_rounded),
                    label: const Text('Change Video'),
                    style: AppTheme.outlineButtonStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
