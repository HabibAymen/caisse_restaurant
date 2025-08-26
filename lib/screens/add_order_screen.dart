import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../services/menu_service.dart';
import 'payment_screen.dart';

class AddOrderScreen extends StatefulWidget {
  @override
  _AddOrderScreenState createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final TextEditingController _tableController = TextEditingController();
  final List<OrderItem> _orderItems = [];
  String _selectedCategory = 'Tous';

  void _addItemToOrder(MenuItem menuItem) {
    setState(() {
      final existingItem = _orderItems.firstWhere(
            (item) => item.id == menuItem.id,
        orElse: () => OrderItem(id: '', name: '', price: 0),
      );

      if (existingItem.id.isNotEmpty) {
        existingItem.quantity++;
      } else {
        _orderItems.add(OrderItem(
          id: menuItem.id,
          name: menuItem.name,
          price: menuItem.price,
          quantity: 1,
        ));
      }
    });
  }

  void _removeItemFromOrder(String itemId) {
    setState(() {
      _orderItems.removeWhere((item) => item.id == itemId);
    });
  }

  void _decreaseItemQuantity(String itemId) {
    setState(() {
      final item = _orderItems.firstWhere((item) => item.id == itemId);
      if (item.quantity > 1) {
        item.quantity--;
      } else {
        _removeItemFromOrder(itemId);
      }
    });
  }

  void _saveOrder() async {
    print('Tentative de sauvegarde de commande');
    print('Table: ${_tableController.text}');
    print('Nombre d\'articles: ${_orderItems.length}');
    if (_tableController.text.isEmpty || _orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez saisir un numéro de table et ajouter des articles')),
      );
      return;
    }

    try {
      final newOrder = Order(
        id: '',
        tableNumber: _tableController.text,
        items: List.from(_orderItems),
        createdAt: DateTime.now(),
      );

      final orderId = await Provider.of<OrderService>(context, listen: false)
          .createOrder(newOrder);

      // Afficher un message de succès
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Commande enregistrée avec succès!')),
      );

      // Rediriger vers l'écran des commandes
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/',
            (route) => false,
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  List<MenuItem> _filteredMenuItems(List<MenuItem> allItems) {
    if (_selectedCategory == 'Tous') return allItems;
    return allItems.where((item) => item.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final menuService = Provider.of<MenuService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Nouvelle Commande'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveOrder,
          ),
        ],
      ),
      body: StreamBuilder<List<MenuItem>>(
        stream: menuService.getMenuItems(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final allMenuItems = snapshot.data ?? [];
          final filteredItems = _filteredMenuItems(allMenuItems);

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: TextField(
                  controller: _tableController,
                  decoration: InputDecoration(
                    labelText: 'Numéro de Table',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  items: ['Tous', 'Plats', 'Entrées', 'Boissons']
                      .map((category) => DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Catégorie',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Menu',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          return ListTile(
                            title: Text(item.name),
                            subtitle: Text('${item.price} FCFA - ${item.category}'),
                            trailing: IconButton(
                              icon: Icon(Icons.add),
                              onPressed: () => _addItemToOrder(item),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Divider(),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Commande en cours',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: 2,
                child: _orderItems.isEmpty
                    ? Center(child: Text('Aucun article ajouté'))
                    : ListView.builder(
                  itemCount: _orderItems.length,
                  itemBuilder: (context, index) {
                    final item = _orderItems[index];
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text('${item.price} FCFA x ${item.quantity}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () => _decreaseItemQuantity(item.id),
                          ),
                          Text('${item.price * item.quantity} FCFA'),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeItemFromOrder(item.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Card(
                margin: EdgeInsets.all(8.0),
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Total: ${_orderItems.fold(0.0, (double sum, item) => sum + (item.price * item.quantity))} FCFA',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _saveOrder,
                        child: Text('Enregistrer la Commande'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, 50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}