import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modul12_artha/user_model.dart';

class FirestoreService {
  final CollectionReference users = FirebaseFirestore.instance.collection(
    'users',
  );

  Stream<QuerySnapshot> getUsers() {
    return users.snapshots();
  }

  Future<void> createUser({String? title, String? description}) {
    return users.add({'title': title, 'description': description});
  }

  Future<void> updateUser(User_model userModel) {
    return users.doc(userModel.id).update({
      'title': userModel.title,
      'description': userModel.description,
    });
  }

  Future<void> deleteUser(String id) {
    return users.doc(id).delete();
  }
}