class ResumeModel {
  final String? id;
  final String userId;
  final String title;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String summary;
  final List<Experience> experience;
  final List<Education> education;
  final List<String> skills;
  final DateTime createdAt;
  final DateTime updatedAt;

  ResumeModel({
    this.id,
    required this.userId,
    required this.title,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.summary,
    required this.experience,
    required this.education,
    required this.skills,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ResumeModel.fromJson(Map<String, dynamic> json, String id) {
    return ResumeModel(
      id: id,
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      summary: json['summary'] ?? '',
      experience: (json['experience'] as List?)
          ?.map((e) => Experience.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      education: (json['education'] as List?)
          ?.map((e) => Education.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      skills: (json['skills'] as List?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'summary': summary,
      'experience': experience.map((e) => e.toJson()).toList(),
      'education': education.map((e) => e.toJson()).toList(),
      'skills': skills,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  ResumeModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? summary,
    List<Experience>? experience,
    List<Education>? education,
    List<String>? skills,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ResumeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      summary: summary ?? this.summary,
      experience: experience ?? this.experience,
      education: education ?? this.education,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Experience {
  final String jobTitle;
  final String company;
  final String startDate;
  final String endDate;
  final String description;

  Experience({
    required this.jobTitle,
    required this.company,
    required this.startDate,
    required this.endDate,
    required this.description,
  });

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      jobTitle: json['jobTitle'] ?? '',
      company: json['company'] ?? '',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobTitle': jobTitle,
      'company': company,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
    };
  }

  Experience copyWith({
    String? jobTitle,
    String? company,
    String? startDate,
    String? endDate,
    String? description,
  }) {
    return Experience(
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
    );
  }
}

class Education {
  final String degree;
  final String institution;
  final String startDate;
  final String endDate;
  final String description;

  Education({
    required this.degree,
    required this.institution,
    required this.startDate,
    required this.endDate,
    required this.description,
  });

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      degree: json['degree'] ?? '',
      institution: json['institution'] ?? '',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'degree': degree,
      'institution': institution,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
    };
  }

  Education copyWith({
    String? degree,
    String? institution,
    String? startDate,
    String? endDate,
    String? description,
  }) {
    return Education(
      degree: degree ?? this.degree,
      institution: institution ?? this.institution,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
    );
  }
}