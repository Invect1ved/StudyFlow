import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/schedule_slot.dart';
import '../models/study_task.dart';
import '../models/subject.dart';
import '../models/user_profile.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String userId) =>
      _firestore.collection('users').doc(userId);

  CollectionReference<Map<String, dynamic>> _subjects(String userId) =>
      _userDoc(userId).collection('subjects');

  CollectionReference<Map<String, dynamic>> _schedule(String userId) =>
      _userDoc(userId).collection('schedule');

  CollectionReference<Map<String, dynamic>> _tasks(String userId) =>
      _userDoc(userId).collection('tasks');

  Future<UserProfile?> getUserProfile(String userId) async {
    final doc = await _userDoc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromMap(doc.data()!);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _userDoc(profile.id).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<void> updateFcmToken(String userId, String? token) async {
    await _userDoc(userId).set({'fcmToken': token}, SetOptions(merge: true));
  }

  Future<List<Subject>> getSubjects(String userId) async {
    final snapshot = await _subjects(userId).get();
    return snapshot.docs
        .map((doc) => Subject.fromMap(doc.data()))
        .toList();
  }

  Future<List<ScheduleSlot>> getSchedule(String userId) async {
    final snapshot = await _schedule(userId).get();
    return snapshot.docs
        .map((doc) => ScheduleSlot.fromMap(doc.data()))
        .toList();
  }

  Future<List<StudyTask>> getTasks(String userId) async {
    final snapshot = await _tasks(userId).get();
    return snapshot.docs
        .map((doc) => StudyTask.fromMap(doc.data()))
        .toList();
  }

  Future<void> saveSubject(Subject subject) async {
    await _subjects(subject.userId).doc(subject.id).set(subject.toMap());
  }

  Future<void> deleteSubject(String userId, String id) async {
    await _subjects(userId).doc(id).delete();
  }

  Future<void> saveScheduleSlot(ScheduleSlot slot) async {
    await _schedule(slot.userId).doc(slot.id).set(slot.toMap());
  }

  Future<void> deleteScheduleSlot(String userId, String id) async {
    await _schedule(userId).doc(id).delete();
  }

  Future<void> saveTask(StudyTask task) async {
    await _tasks(task.userId).doc(task.id).set(task.toMap());
  }

  Future<void> deleteTask(String userId, String id) async {
    await _tasks(userId).doc(id).delete();
  }

  Future<void> deleteScheduleBySubject(String userId, String subjectId) async {
    final snapshot = await _schedule(userId)
        .where('subjectId', isEqualTo: subjectId)
        .get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> clearSubjectFromTasks(String userId, String subjectId) async {
    final snapshot = await _tasks(userId)
        .where('subjectId', isEqualTo: subjectId)
        .get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'subjectId': null});
    }
    await batch.commit();
  }
}
