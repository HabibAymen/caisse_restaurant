import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Order order;

  OrderDetailsScreen({required this.order});

  @override
  _OrderDetailsScreenState createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final TextEditingController _amountController = TextEditingController();
  double _changeDue = 0.0;

  void _calculateChange() {
    final paidAmount = double.tryParse(_amountController.text) ?? 0;
    setState(() {
      _changeDue = paidAmount - widget.order.totalAmount;
    });
  }

  void _confirmPayment() async {
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez entrer le montant payé')),
      );
      return;
    }

    final paidAmount = double.parse(_amountController.text);
    if (paidAmount < widget.order.totalAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Le montant payé est insuffisant')),
      );
      return;
    }

    try {
      await Provider.of<OrderService>(context, listen: false)
          .markOrderAsPaid(widget.order.id, paidAmount, _changeDue);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Paiement confirmé avec succès!')),
      );

      Navigator.pop(context); // Retour à la liste
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Commande Table ${widget.order.tableNumber}'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Détails de la commande
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Détails de la commande',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    ...widget.order.items.map((item) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.name} x ${item.quantity}'),
                          Text('${item.price * item.quantity} FCFA'),
                        ],
                      ),
                    )),
                    Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('${widget.order.totalAmount} FCFA',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // Formulaire de paiement
            Text(
              'Paiement',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),

            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: 'Montant payé (FCFA)',
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(Icons.calculate),
                  onPressed: _calculateChange,
                ),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) => _calculateChange(),
            ),
            SizedBox(height: 10),

            if (_changeDue != 0)
              Card(
                color: _changeDue >= 0 ? Colors.green[50] : Colors.red[50],
                child: Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text(
                    _changeDue >= 0
                        ? 'Monnaie à rendre: ${_changeDue} FCFA'
                        : 'Montant insuffisant: ${-_changeDue} FCFA manquants',
                    style: TextStyle(
                      fontSize: 16,
                      color: _changeDue >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _changeDue >= 0 ? _confirmPayment : null,
              child: Text('Confirmer le Paiement'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}