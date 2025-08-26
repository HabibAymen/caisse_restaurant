// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
// import '../services/order_service.dart';
// import 'order_details_screen.dart';
//
// class PendingOrdersScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final orderService = Provider.of<OrderService>(context);
//     final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
//
//     return Scaffold(
//       appBar: AppBar(title: Text('Commandes en attente')),
//       body: StreamBuilder<List<Order>>(
//         stream: orderService.getPendingOrders(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Center(child: CircularProgressIndicator());
//           }
//
//           if (snapshot.hasError) {
//             return Center(child: Text('Erreur de chargement'));
//           }
//
//           final orders = snapshot.data ?? [];
//
//           if (orders.isEmpty) {
//             return Center(child: Text('Aucune commande en attente'));
//           }
//
//           return ListView.builder(
//             itemCount: orders.length,
//             itemBuilder: (context, index) {
//               final order = orders[index];
//               return Card(
//                 margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 child: ListTile(
//                   title: Text('Table ${order.tableNumber}'),
//                   subtitle: Text(dateFormat.format(order.createdAt)),
//                   trailing: Text('${order.items.length} articles'),
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => OrderDetailsScreen(order: order),
//                       ),
//                     );
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }