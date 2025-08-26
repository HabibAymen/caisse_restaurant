import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../services/order_service.dart';
import '../services/menu_service.dart';

class EditOrderScreen extends StatefulWidget {
  final Order order;

  EditOrderScreen({required this.order});

  @override
  _EditOrderScreenState createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  final TextEditingController _tableController = TextEditingController();
  late List<OrderItem> _orderItems;
  String _selectedCategory = 'Tous';

  @override
  void initState() {
    super.initState();
    _tableController.text = widget.order.tableNumber;
    _orderItems = List.from(widget.order.items);
  }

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

  void _updateItemQuantity(String itemId, int newQuantity) {
    setState(() {
      final item = _orderItems.firstWhere((item) => item.id == itemId);
      if (newQuantity > 0) {
        item.quantity = newQuantity;
      } else {
        _removeItemFromOrder(itemId);
      }
    });
  }

  void _saveChanges() async {
    if (_tableController.text.isEmpty || _orderItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez saisir un numéro de table et ajouter des articles')),
      );
      return;
    }

    try {
      final updatedOrder = widget.order.copyWith(
        tableNumber: _tableController.text,
        items: _orderItems,
      );

      await Provider.of<OrderService>(context, listen: false)
          .updateOrder(updatedOrder);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Commande modifiée avec succès!')),
      );

      Navigator.pop(context); // Retour à la liste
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
        title: Text('Modifier Commande Table ${widget.order.tableNumber}'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveChanges,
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
              // Champ numéro de table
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

              // Filtre par catégorie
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

              // Menu des articles disponibles
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Menu - Ajouter des articles',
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

              // Articles actuels de la commande
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Articles dans la commande',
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
                      subtitle: Text('${item.price} FCFA'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove),
                            onPressed: () => _updateItemQuantity(
                                item.id, item.quantity - 1),
                          ),
                          SizedBox(
                            width: 40,
                            child: TextField(
                              textAlign: TextAlign.center,
                              controller: TextEditingController(
                                  text: item.quantity.toString()),
                              keyboardType: TextInputType.number,
                              onChanged: (value) {
                                final newQuantity = int.tryParse(value) ?? 1;
                                _updateItemQuantity(item.id, newQuantity);
                              },
                              decoration: InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(4),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.add),
                            onPressed: () => _updateItemQuantity(
                                item.id, item.quantity + 1),
                          ),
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

              // Total et bouton de sauvegarde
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
                        onPressed: _saveChanges,
                        child: Text('Sauvegarder les modifications'),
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