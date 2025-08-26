import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  OrderItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  // Add this factory method to convert Map to OrderItem
  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      price: _parseDouble(map['price']),
      quantity: _parseInt(map['quantity']),
    );
  }
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 1;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 1;
    return 1;
  }

  // Add this method to convert OrderItem to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }
}

class Order {
  final String id;
  final String tableNumber;
  final List<OrderItem> items;
  final DateTime createdAt;
  bool isPaid;
  double? amountPaid;
  double? changeDue;
  final String? waiterId;

  Order({
    required this.id,
    required this.tableNumber,
    required this.items,
    required this.createdAt,
    this.isPaid = false,
    this.amountPaid,
    this.changeDue,
    this.waiterId,
  });
  Order copyWith({
    String? id,
    String? tableNumber,
    List<OrderItem>? items,
    DateTime? createdAt,
    bool? isPaid,
    double? amountPaid,
    double? changeDue,
    String? waiterId,
  }) {
    return Order(
      id: id ?? this.id,
      tableNumber: tableNumber ?? this.tableNumber,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      isPaid: isPaid ?? this.isPaid,
      amountPaid: amountPaid ?? this.amountPaid,
      changeDue: changeDue ?? this.changeDue,
      waiterId: waiterId ?? this.waiterId,
    );
  }
  double get totalAmount {
    return items.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  void calculateChange(double paidAmount) {
    amountPaid = paidAmount;
    changeDue = paidAmount - totalAmount;
    isPaid = true;
  }

  factory Order.fromFirestore(Map<String, dynamic> data) {
    try {
      // Gestion sécurisée des items
      List<OrderItem> orderItems = [];
      if (data['items'] != null && data['items'] is List) {
        final itemsList = data['items'] as List;
        for (var item in itemsList) {
          if (item is Map<String, dynamic>) {
            orderItems.add(OrderItem.fromMap(item));
          }
        }
      }

      return Order(
        id: data['id']?.toString() ?? '',
        tableNumber: data['tableNumber']?.toString() ?? '',
        items: orderItems,
        createdAt: _parseTimestamp(data['createdAt']),
        isPaid: data['isPaid'] ?? false,
        amountPaid: _parseDouble(data['amountPaid']),
        changeDue: _parseDouble(data['changeDue']),
        waiterId: data['waiterId']?.toString(),
      );
    } catch (e) {
      print('Erreur parsing Order: $e');
      print('Data reçu: $data');
      rethrow;
    }
  }

// Méthodes helpers pour le parsing sécurisé
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    } else if (timestamp is DateTime) {
      return timestamp;
    } else {
      return DateTime.now();
    }
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Map<String, dynamic> toMap() {
    return {
      'tableNumber': tableNumber,
      'items': items.map((item) => item.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'isPaid': isPaid,
      'amountPaid': amountPaid,
      'changeDue': changeDue,
      'waiterId': waiterId,
    };
  }
}