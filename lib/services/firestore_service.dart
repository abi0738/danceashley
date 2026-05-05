import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/class_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- CRUD USUARIOS ---

  Future<void> saveUser(UserModel user) async {
    await _db.collection('usuarios').doc(user.uid).set(user.toMap());
  }

  Stream<List<UserModel>> getUsers() {
    return _db.collection('usuarios').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> updateUser(UserModel user) async {
    await _db.collection('usuarios').doc(user.uid).update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await _db.collection('usuarios').doc(uid).delete();
  }

  Future<UserModel?> getUserData(String uid) async {
    var doc = await _db.collection('usuarios').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // --- CRUD CLASES ---

  Future<void> addClass(ClassModel classData) async {
    await _db.collection('clases').add(classData.toMap());
  }

  Stream<List<ClassModel>> getClasses() {
    return _db.collection('clases').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ClassModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> updateClass(ClassModel classData) async {
    await _db.collection('clases').doc(classData.id).update(classData.toMap());
  }

  Future<void> deleteClass(String id) async {
    await _db.collection('clases').doc(id).delete();
  }
}
