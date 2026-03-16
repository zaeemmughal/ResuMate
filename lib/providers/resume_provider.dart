import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/ai_service.dart';
import '../models/resume_model.dart';

class ResumeProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final AIService _aiService = AIService();

  List<ResumeModel> _resumes = [];
  ResumeModel? _currentResume;
  bool _isLoading = false;
  bool _isGenerating = false;

  // Getters
  List<ResumeModel> get resumes => _resumes;
  ResumeModel? get currentResume => _currentResume;
  bool get isLoading => _isLoading;
  bool get isGenerating => _isGenerating;

  // Set current resume for viewing/editing
  void setCurrentResume(ResumeModel? resume) {
    _currentResume = resume;
    notifyListeners();
  }

  // Get user resumes stream
  Stream<List<ResumeModel>> getUserResumesStream(String userId) {
    return _firestoreService.getUserResumes(userId);
  }

  // Create a new resume
  Future<void> createResume(ResumeModel resume) async {
    _isLoading = true;
    notifyListeners();

    try {
      String resumeId = await _firestoreService.createResume(resume);
      _currentResume = resume.copyWith(id: resumeId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing resume
  Future<void> updateResume(String userId, String resumeId, ResumeModel resume) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.updateResume(userId, resumeId, resume);
      _currentResume = resume;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Delete a resume
  Future<void> deleteResume(String userId, String resumeId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _firestoreService.deleteResume(userId, resumeId);
      if (_currentResume?.id == resumeId) {
        _currentResume = null;
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get a single resume
  Future<ResumeModel?> getResume(String userId, String resumeId) async {
    try {
      return await _firestoreService.getResume(userId, resumeId);
    } catch (e) {
      rethrow;
    }
  }

  // AI: Generate professional summary
  Future<String> generateSummary({
    required String jobTitle,
    required int yearsOfExperience,
    required List<String> skills,
    String? additionalInfo,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final summary = await _aiService.generateSummary(
        jobTitle: jobTitle,
        yearsOfExperience: yearsOfExperience,
        skills: skills,
        additionalInfo: additionalInfo,
      );
      return summary;
    } catch (e) {
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // AI: Generate job description
  Future<String> generateJobDescription({
    required String jobTitle,
    required String company,
    required String duration,
    String? responsibilities,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final description = await _aiService.generateJobDescription(
        jobTitle: jobTitle,
        company: company,
        duration: duration,
        responsibilities: responsibilities,
      );
      return description;
    } catch (e) {
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // AI: Improve existing content
  Future<String> improveContent(String content, String contentType) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final improvedContent = await _aiService.improveContent(content, contentType);
      return improvedContent;
    } catch (e) {
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // AI: Generate skills suggestions
  Future<List<String>> generateSkillsSuggestions(String jobTitle) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final skills = await _aiService.generateSkillsSuggestions(jobTitle);
      return skills;
    } catch (e) {
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // AI: Generate full resume content
  Future<Map<String, dynamic>> generateFullResumeContent({
    required String targetJobTitle,
    required String currentJobTitle,
    required int yearsOfExperience,
    required List<String> skills,
    String? additionalInfo,
  }) async {
    _isGenerating = true;
    notifyListeners();

    try {
      final content = await _aiService.generateFullResumeContent(
        targetJobTitle: targetJobTitle,
        currentJobTitle: currentJobTitle,
        yearsOfExperience: yearsOfExperience,
        skills: skills,
        additionalInfo: additionalInfo,
      );
      return content;
    } catch (e) {
      rethrow;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

  // Get resumes count for a user
  Future<int> getResumesCount(String userId) async {
    try {
      return await _firestoreService.getResumesCount(userId);
    } catch (e) {
      rethrow;
    }
  }

  // Clear current resume
  void clearCurrentResume() {
    _currentResume = null;
    notifyListeners();
  }

  // Refresh resumes list
  void refreshResumes() {
    notifyListeners();
  }
}