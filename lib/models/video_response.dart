class VideoUploadResponse {
  final String jobId;
  final String status;
  final String message;
  final DateTime createdAt;

  VideoUploadResponse({
    required this.jobId,
    required this.status,
    required this.message,
    required this.createdAt,
  });

  factory VideoUploadResponse.fromJson(Map<String, dynamic> json) {
    return VideoUploadResponse(
      jobId: json['job_id'] ?? '',
      status: json['status'] ?? '',
      message: json['message'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'job_id': jobId,
      'status': status,
      'message': message,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
