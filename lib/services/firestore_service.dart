import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/resume_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new resume
  Future<String> createResume(ResumeModel resume) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('users')
          .doc(resume.userId)
          .collection('resumes')
          .add(resume.toJson());

      return docRef.id;
    } on FirebaseException catch (e) {
      throw Exception('Failed to create resume: ${e.message}');
    } catch (e) {
      throw Exception('Failed to create resume: ${e.toString()}');
    }
  }

  // Update an existing resume
  Future<void> updateResume(String userId, String resumeId, ResumeModel resume) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .doc(resumeId)
          .update(resume.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to update resume: ${e.message}');
    } catch (e) {
      throw Exception('Failed to update resume: ${e.toString()}');
    }
  }

  // Delete a resume
  Future<void> deleteResume(String userId, String resumeId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .doc(resumeId)
          .delete();
    } on FirebaseException catch (e) {
      throw Exception('Failed to delete resume: ${e.message}');
    } catch (e) {
      throw Exception('Failed to delete resume: ${e.toString()}');
    }
  }

  // Get a single resume
  Future<ResumeModel?> getResume(String userId, String resumeId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .doc(resumeId)
          .get();

      if (doc.exists && doc.data() != null) {
        return ResumeModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get resume: ${e.message}');
    } catch (e) {
      throw Exception('Failed to get resume: ${e.toString()}');
    }
  }

  // Get all resumes for a user (Stream)
  Stream<List<ResumeModel>> getUserResumes(String userId) {
    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .orderBy('updatedAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs.map((doc) {
          return ResumeModel.fromJson(
            doc.data(),
            doc.id,
          );
        }).toList();
      });
    } catch (e) {
      throw Exception('Failed to get resumes stream: ${e.toString()}');
    }
  }

  // Get all resumes for a user (Future - one time fetch)
  Future<List<ResumeModel>> getUserResumesList(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .orderBy('updatedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return ResumeModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to get resumes: ${e.message}');
    } catch (e) {
      throw Exception('Failed to get resumes: ${e.toString()}');
    }
  }

  // Get resumes count
  Future<int> getResumesCount(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .get();

      return snapshot.docs.length;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get resumes count: ${e.message}');
    } catch (e) {
      throw Exception('Failed to get resumes count: ${e.toString()}');
    }
  }

  // Search resumes by title
  Future<List<ResumeModel>> searchResumesByTitle(String userId, String query) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return snapshot.docs.map((doc) {
        return ResumeModel.fromJson(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to search resumes: ${e.message}');
    } catch (e) {
      throw Exception('Failed to search resumes: ${e.toString()}');
    }
  }

  // Delete all resumes for a user
  Future<void> deleteAllUserResumes(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .get();

      WriteBatch batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception('Failed to delete all resumes: ${e.message}');
    } catch (e) {
      throw Exception('Failed to delete all resumes: ${e.toString()}');
    }
  }

  // Duplicate a resume
  Future<String> duplicateResume(String userId, String resumeId) async {
    try {
      // Get the original resume
      ResumeModel? originalResume = await getResume(userId, resumeId);

      if (originalResume == null) {
        throw Exception('Resume not found');
      }

      // Create a copy with updated title and dates
      final duplicatedResume = originalResume.copyWith(
        id: null,
        title: '${originalResume.title} (Copy)',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save the duplicated resume
      return await createResume(duplicatedResume);
    } catch (e) {
      throw Exception('Failed to duplicate resume: ${e.toString()}');
    }
  }

  // Get latest resume
  Future<ResumeModel?> getLatestResume(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .orderBy('updatedAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ResumeModel.fromJson(
          snapshot.docs.first.data() as Map<String, dynamic>,
          snapshot.docs.first.id,
        );
      }
      return null;
    } on FirebaseException catch (e) {
      throw Exception('Failed to get latest resume: ${e.message}');
    } catch (e) {
      throw Exception('Failed to get latest resume: ${e.toString()}');
    }
  }

  // Batch update multiple resumes
  Future<void> batchUpdateResumes(
      String userId,
      List<String> resumeIds,
      Map<String, dynamic> updates,
      ) async {
    try {
      WriteBatch batch = _firestore.batch();

      for (String resumeId in resumeIds) {
        DocumentReference docRef = _firestore
            .collection('users')
            .doc(userId)
            .collection('resumes')
            .doc(resumeId);

        batch.update(docRef, updates);
      }

      await batch.commit();
    } on FirebaseException catch (e) {
      throw Exception('Failed to batch update resumes: ${e.message}');
    } catch (e) {
      throw Exception('Failed to batch update resumes: ${e.toString()}');
    }
  }

  // Check if resume exists
  Future<bool> resumeExists(String userId, String resumeId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('resumes')
          .doc(resumeId)
          .get();

      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}