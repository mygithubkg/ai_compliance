import 'dart:convert';

class User {
  final int id;
  final String email;
  final String companyName;

  User({required this.id, required this.email, required this.companyName});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _asInt(json['id']),
      email: json['email'] ?? '',
      companyName: json['company_name'] ?? json['companyName'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'company_name': companyName,
      };
}

class NewsArticle {
  final String title;
  final String description;
  final double riskScore;
  final String source;

  NewsArticle({
    required this.title,
    required this.description,
    required this.riskScore,
    required this.source,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      riskScore: _asDouble(json['risk_score'] ?? json['riskScore']),
      source: json['source'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'risk_score': riskScore,
        'source': source,
      };
}

class ScanLog {
  final int id;
  final double deepfakeScore;
  final bool isDeepfake;
  final String fileType;

  ScanLog({
    required this.id,
    required this.deepfakeScore,
    required this.isDeepfake,
    required this.fileType,
  });

  factory ScanLog.fromJson(Map<String, dynamic> json) {
    return ScanLog(
      id: _asInt(json['id']),
      deepfakeScore: _asDouble(json['deepfake_score'] ?? json['deepfakeScore']),
      isDeepfake: json['is_deepfake'] ?? json['isDeepfake'] ?? false,
      fileType: json['file_type'] ?? json['fileType'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'deepfake_score': deepfakeScore,
        'is_deepfake': isDeepfake,
        'file_type': fileType,
      };
}

class AuditResult {
  final int id;
  final double riskScore;
  final List<String> redFlags;

  AuditResult({
    required this.id,
    required this.riskScore,
    required this.redFlags,
  });

  factory AuditResult.fromJson(Map<String, dynamic> json) {
    final flags = json['red_flags'] ?? json['redFlags'] ?? [];
    return AuditResult(
      id: _asInt(json['id']),
      riskScore: _asDouble(json['risk_score'] ?? json['riskScore']),
      redFlags: List<String>.from(flags.map((f) => '$f')),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'risk_score': riskScore,
        'red_flags': redFlags,
      };
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  return int.tryParse(value.toString()) ?? 0;
}

double _asDouble(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

String encodeJson(Map<String, dynamic> json) => jsonEncode(json);
