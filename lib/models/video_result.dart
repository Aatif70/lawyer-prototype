class VideoResult {
  final String jobId;
  final String videoFilename;
  final int videoSize;
  final double videoDuration;
  final Transcription transcription;
  final List<Entity> entities;
  final Summary summary;
  final double processingTime;
  final DateTime createdAt;

  VideoResult({
    required this.jobId,
    required this.videoFilename,
    required this.videoSize,
    required this.videoDuration,
    required this.transcription,
    required this.entities,
    required this.summary,
    required this.processingTime,
    required this.createdAt,
  });

  factory VideoResult.fromJson(Map<String, dynamic> json) {
    return VideoResult(
      jobId: json['job_id'] ?? '',
      videoFilename: json['video_filename'] ?? '',
      videoSize: json['video_size'] ?? 0,
      videoDuration: (json['video_duration'] ?? 0.0).toDouble(),
      transcription: Transcription.fromJson(json['transcription'] ?? {}),
      entities: (json['entities'] as List<dynamic>?)
          ?.map((e) => Entity.fromJson(e))
          .toList() ?? [],
      summary: Summary.fromJson(json['summary'] ?? {}),
      processingTime: (json['processing_time'] ?? 0.0).toDouble(),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class Transcription {
  final String text;
  final String language;
  final double duration;
  final double confidence;

  Transcription({
    required this.text,
    required this.language,
    required this.duration,
    required this.confidence,
  });

  factory Transcription.fromJson(Map<String, dynamic> json) {
    return Transcription(
      text: json['text'] ?? '',
      language: json['language'] ?? '',
      duration: (json['duration'] ?? 0.0).toDouble(),
      confidence: (json['confidence'] ?? 0.0).toDouble(),
    );
  }
}

class Entity {
  final String text;
  final String type;
  final double confidence;
  final String context;

  Entity({
    required this.text,
    required this.type,
    required this.confidence,
    required this.context,
  });

  factory Entity.fromJson(Map<String, dynamic> json) {
    return Entity(
      text: json['text'] ?? '',
      type: json['type'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      context: json['context'] ?? '',
    );
  }
}

class Summary {
  final Map<String, List<Entity>> keyEntities;
  final int totalEntities;
  final List<String> entityTypesFound;
  final int transcriptionLength;
  final String summary;

  Summary({
    required this.keyEntities,
    required this.totalEntities,
    required this.entityTypesFound,
    required this.transcriptionLength,
    required this.summary,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    Map<String, List<Entity>> keyEntities = {};
    if (json['key_entities'] != null) {
      json['key_entities'].forEach((key, value) {
        if (value is List) {
          keyEntities[key] = value.map((e) => Entity.fromJson(e)).toList();
        }
      });
    }

    return Summary(
      keyEntities: keyEntities,
      totalEntities: json['total_entities'] ?? 0,
      entityTypesFound: List<String>.from(json['entity_types_found'] ?? []),
      transcriptionLength: json['transcription_length'] ?? 0,
      summary: json['summary'] ?? '',
    );
  }
}
