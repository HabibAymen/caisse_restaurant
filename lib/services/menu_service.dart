import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item.dart';

class MenuService {
  final CollectionReference _menuCollection =
  FirebaseFirestore.instance.collection('menu');

  // Récupérer tous les articles
  Stream<List<MenuItem>> getMenuItems() {
    return _menuCollection
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MenuItem.fromFirestore(
            doc.data() as Map<String, dynamic>..['id'] = doc.id);
      }).toList();
    });
  }

  // Ajouter un nouvel article
  Future<void> addMenuItem(MenuItem item) async {
    await _menuCollection.add(item.toMap());
  }

  // Mettre à jour un article
  Future<void> updateMenuItem(String id, MenuItem item) async {
    await _menuCollection.doc(id).update(item.toMap());
  }

  // Supprimer un article (logiquement)
  Future<void> disableMenuItem(String id) async {
    await _menuCollection.doc(id).update({'isAvailable': false});
  }
}