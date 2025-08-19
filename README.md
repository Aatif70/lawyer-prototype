# Moksha - Video Processing App

A Flutter application that extracts entities and insights from videos using AI, with the ability to generate legal documents automatically.

## Features

### 🎥 Video Input Options
- **Record Video**: Capture new videos with guided script prompts
- **Upload Video**: Select existing videos from device storage
- **Supported Formats**: MP4, AVI, MOV, MKV, WMV, FLV

### 🤖 AI-Powered Analysis
- **Entity Extraction**: Automatically identifies persons, locations, organizations, dates, money, phone numbers, emails, and more
- **Speech Transcription**: Converts video audio to text with confidence scoring
- **Content Analysis**: Generates comprehensive summaries and insights

### 📄 Document Generation
- **Auto-fill Documents**: Automatically populates legal documents with extracted data
- **Document Types**: Rental Agreement, NDA, Employment Contract, Service Agreement, Partnership Agreement, Consulting Agreement
- **Highlighted Fields**: Shows which information was auto-filled from video analysis

### 🎨 Modern UI/UX
- **Google Gemini Design**: Follows Google's latest design principles
- **Smooth Animations**: Fade-in effects, progress indicators, and smooth transitions
- **Responsive Layout**: Optimized for various screen sizes

## Screens

1. **Splash Screen**: App initialization with animated logo
2. **Choose Input**: Select between recording or uploading video
3. **Video Recording**: Camera interface with guided script prompts
4. **File Upload**: Video selection with preview and description
5. **Upload Progress**: Real-time upload and processing status
6. **Processing Status**: Backend processing with step-by-step updates
7. **Results**: Display extracted entities and transcription
8. **Document Preview**: Generated document with highlighted auto-filled fields

## API Integration

### Endpoints
- `POST /api/v1/video/upload` - Upload video files
- `GET /api/v1/video/result/{job_id}` - Get processing results
- `DELETE /api/v1/video/job/{job_id}` - Cancel processing job

### Response Format
The app handles comprehensive video analysis responses including:
- Entity extraction with confidence scores
- Transcription with language detection
- Summary statistics and insights
- Processing metadata

## Setup Instructions

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Dart SDK
- Android Studio / Xcode for mobile development
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd prototype
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure API**
   - Update `lib/constants/api_constants.dart` with your API base URL
   - Ensure your API endpoints match the expected format

4. **Run the app**
   ```bash
   flutter run
   ```

### Environment Setup

#### Android
- Ensure Android SDK is properly configured
- Grant camera and storage permissions when prompted

#### iOS
- Ensure Xcode and iOS development tools are installed
- Grant camera and photo library permissions when prompted

## Dependencies

### Core Dependencies
- `flutter`: Flutter SDK
- `google_fonts`: Modern typography
- `provider`: State management
- `http` & `dio`: HTTP client for API calls
- `shared_preferences`: Local data storage

### Video & Camera
- `camera`: Camera functionality
- `video_player`: Video playback
- `image_picker`: File selection
- `file_picker`: Advanced file picking

### UI Components
- `flutter_spinkit`: Loading animations
- `shimmer`: Skeleton loading effects
- `lottie`: Advanced animations

### Permissions
- `permission_handler`: Camera and storage permissions

## Project Structure

```
lib/
├── constants/
│   ├── api_constants.dart      # API endpoints and configuration
│   └── app_theme.dart         # App theme and styling
├── models/
│   ├── video_response.dart     # Upload response model
│   └── video_result.dart      # Analysis result model
├── services/
│   ├── api_service.dart        # API communication
│   └── storage_service.dart    # Local data management
├── data/
│   └── recording_script.dart   # Predefined script prompts
├── screens/
│   ├── splash_screen.dart      # App initialization
│   ├── choose_input_screen.dart # Video input selection
│   ├── video_recording_screen.dart # Camera recording
│   ├── file_upload_screen.dart # File selection
│   ├── upload_progress_screen.dart # Upload status
│   ├── processing_status_screen.dart # Processing updates
│   ├── results_screen.dart     # Analysis results
│   └── document_preview_screen.dart # Generated documents
└── main.dart                   # App entry point
```

## Usage

### Recording a Video
1. Select "Record Video" from the input screen
2. Follow the guided script prompts
3. Record your video with the camera
4. Add an optional description
5. Wait for processing to complete

### Uploading a Video
1. Select "Upload Video" from the input screen
2. Choose a video file from your device
3. Add a description for context
4. Upload and wait for processing

### Viewing Results
- Browse extracted entities by category
- Review transcription with confidence scores
- Export or share results
- Generate legal documents

### Document Generation
1. Select document type from the results screen
2. Review auto-filled information (highlighted)
3. Customize content if needed
4. Finalize and download the document

## Configuration

### API Configuration
Update the following in `lib/constants/api_constants.dart`:
```dart
static const String baseUrl = 'https://your-api-base-url.com';
```

### Theme Customization
Modify colors, fonts, and styles in `lib/constants/app_theme.dart`

### Script Customization
Update recording prompts in `lib/data/recording_script.dart`

## Permissions

The app requires the following permissions:
- **Camera**: For video recording
- **Storage**: For file access and video uploads
- **Microphone**: For audio recording during video capture

## Troubleshooting

### Common Issues

1. **Camera not working**
   - Ensure camera permissions are granted
   - Check device camera availability

2. **Upload failures**
   - Verify API endpoint configuration
   - Check network connectivity
   - Ensure video file format is supported

3. **Processing errors**
   - Check API response format
   - Verify job ID handling
   - Review error logs

### Debug Mode
Enable debug logging by setting:
```dart
debugShowCheckedModeBanner: true
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Roadmap

- [ ] PDF export functionality
- [ ] Advanced document templates
- [ ] Batch video processing
- [ ] Offline processing capabilities
- [ ] Multi-language support
- [ ] Advanced analytics dashboard
