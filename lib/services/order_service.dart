import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as models;

class OrderService {
  final CollectionReference _ordersCollection =
  FirebaseFirestore.instance.collection('orders');

  // Créer une commande
  Future<String> createOrder(models.Order order) async {
    try {
      final docRef = await _ordersCollection.add(order.toMap());
      return docRef.id;
    } catch (e) {
      print('Erreur createOrder: $e');
      rethrow;
    }
  }

  // Commandes NON payées (isPaid = false)
  Stream<List<models.Order>> getPendingOrders() {
    return _ordersCollection
        .where('isPaid', isEqualTo: false)  // ← Ici false
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return models.Order.fromFirestore({...data, 'id': doc.id});
      }).toList();
    });
  }
  // Mettre à jour une commande existante
  Future<void> updateOrder(models.Order order) async {
    try {
      await _ordersCollection.doc(order.id).update(order.toMap());
      print('Commande ${order.id} mise à jour avec succès');
    } catch (e) {
      print('Erreur updateOrder: $e');
      rethrow;
    }
  }

  // Commandes payées (isPaid = true)
  Stream<List<models.Order>> getPaidOrders() {
    return _ordersCollection
        .where('isPaid', isEqualTo: true)  // ← Ici true
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return models.Order.fromFirestore({...data, 'id': doc.id});
      }).toList();
    });
  }

  // Marquer une commande comme payée
  Future<void> markOrderAsPaid(String orderId, double amountPaid, double changeDue) async {
    try {
      await _ordersCollection.doc(orderId).update({
        'isPaid': true,
        'amountPaid': amountPaid,
        'changeDue': changeDue,
        'paidAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur markOrderAsPaid: $e');
      rethrow;
    }
  }

  // Méthode alternative si les index posent problème
  Stream<List<models.Order>> getAllOrders() {
    return _ordersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return models.Order.fromFirestore({...data, 'id': doc.id});
      }).toList();
    });
  }
}