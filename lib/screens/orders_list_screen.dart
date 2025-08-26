import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import 'order_details_screen.dart';
import 'add_order_screen.dart';
import 'edit_order_screen.dart';
import 'paid_order_details_screen.dart';

class OrdersListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final orderService = Provider.of<OrderService>(context);
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Commandes'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'En Attente', icon: Icon(Icons.access_time)),
              Tab(text: 'Historique', icon: Icon(Icons.history)),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          child: Icon(Icons.add),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddOrderScreen()),
          ),
        ),
        body: TabBarView(
          children: [
            // ONGLET 1: Commandes NON payées (isPaid = false)
            StreamBuilder<List<Order>>(
              stream: orderService.getPendingOrders(), // ← Stream pour false
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Erreur de chargement'));
                }

                final orders = snapshot.data ?? [];
                return _buildOrdersList(orders, dateFormat, false);
              },
            ),

            // ONGLET 2: Commandes payées (isPaid = true)
            StreamBuilder<List<Order>>(
              stream: orderService.getPaidOrders(), // ← Stream pour true
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Erreur de chargement'));
                }

                final orders = snapshot.data ?? [];
                return _buildOrdersList(orders, dateFormat, true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersList(List<Order> orders, DateFormat dateFormat, bool isPaidTab) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPaidTab ? Icons.history : Icons.access_time,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              isPaidTab ? 'Aucune commande payée' : 'Aucune commande en attente',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];

        return Card(
          margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: Icon(
              order.isPaid ? Icons.check_circle : Icons.access_time,
              color: order.isPaid ? Colors.green : Colors.orange,
            ),
            title: Text('Table ${order.tableNumber}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateFormat.format(order.createdAt)),
                Text('${order.items.length} articles - ${order.totalAmount} FCFA'),
              ],
            ),
            trailing: order.isPaid
                ? null
                : Icon(Icons.arrow_forward_ios, size: 16),
            // Dans la méthode _buildOrdersList, modifiez le onTap :
            onTap: () {
              if (!order.isPaid) {
                // Commandes non payées → écran de paiement
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailsScreen(order: order),
                  ),
                );
              } else {
                // Commandes payées → écran de détails
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaidOrderDetailsScreen(order: order),
                  ),
                );
              }
            },

          ),
        );
      },
    );
  }
}