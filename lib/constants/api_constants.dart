class ApiConstants {
  // Base URL - Update this with your actual API base URL
  static const String baseUrl = 'https://629f2ee50161.ngrok-free.app';
  
  // API Endpoints
  static const String videoUpload = '/api/v1/video/upload';
  static const String videoResult = '/api/v1/video/result';
  static const String cancelJob = '/api/v1/video/job';
  
  // HTTP Headers
  static const Map<String, String> defaultHeaders = {
    // Do not force JSON for all requests; let Dio set Content-Type for multipart
    'Accept': 'application/json',
  };
  
  // Timeouts
  static const int connectionTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 60000; // 60 seconds
  
  // API Response Status
  static const String statusCompleted = 'completed';
  static const String statusProcessing = 'processing';
  static const String statusFailed = 'failed';
}
