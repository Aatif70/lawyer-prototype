import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../models/video_response.dart';
import '../models/video_result.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: Duration(milliseconds: ApiConstants.connectionTimeout),
      receiveTimeout: Duration(milliseconds: ApiConstants.receiveTimeout),
      headers: ApiConstants.defaultHeaders,
    ));

    // Add interceptors for logging and error handling
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    ));
  }

  // Upload video file
  Future<VideoUploadResponse> uploadVideo({
    required File videoFile,
    required String description,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      String fileName = videoFile.path.split('/').last;
      
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          videoFile.path,
          filename: fileName,
          contentType: MediaType('video', 'mp4'),
        ),
        'description': description,
      });

      Response response = await _dio.post(
        ApiConstants.videoUpload,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          // Let Dio set the correct boundary header automatically
        ),
        onSendProgress: onSendProgress,
      );

      if (response.statusCode == 200) {
        return VideoUploadResponse.fromJson(response.data);
      } else {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Upload failed: $e');
    }
  }

  // Get video processing result
  Future<VideoResult> getVideoResult(String jobId) async {
    try {
      Response response = await _dio.get(
        '${ApiConstants.videoResult}/$jobId',
      );

      if (response.statusCode == 200) {
        return VideoResult.fromJson(response.data);
      } else {
        throw Exception('Failed to get result with status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to get result: $e');
    }
  }

  // Cancel video processing job
  Future<bool> cancelJob(String jobId) async {
    try {
      Response response = await _dio.delete(
        '${ApiConstants.cancelJob}/$jobId',
      );

      return response.statusCode == 200;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to cancel job: $e');
    }
  }

  // Check job status
  Future<String> checkJobStatus(String jobId) async {
    try {
      Response response = await _dio.get(
        '${ApiConstants.videoResult}/$jobId',
      );

      if (response.statusCode == 200) {
        return response.data['status'] ?? 'unknown';
      } else {
        throw Exception('Failed to check status: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Failed to check status: $e');
    }
  }

  // Helper method to handle Dio errors
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('Connection timeout. Please check your internet connection.');
      case DioExceptionType.sendTimeout:
        return Exception('Send timeout. Please try again.');
      case DioExceptionType.receiveTimeout:
        return Exception('Receive timeout. Please try again.');
      case DioExceptionType.badResponse:
        return Exception('Server error: ${e.response?.statusCode} - ${e.response?.statusMessage}');
      case DioExceptionType.cancel:
        return Exception('Request was cancelled.');
      case DioExceptionType.connectionError:
        return Exception('Connection error. Please check your internet connection.');
      default:
        return Exception('Network error: ${e.message}');
    }
  }
}
