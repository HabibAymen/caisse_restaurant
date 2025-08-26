import '../services/menu_service.dart';
import '../models/menu_item.dart';

class MenuInitializer {
  static Future<void> initializeMenu() async {
    final menuService = MenuService();
    final allItems = [
      // 🍕 PLATS PRINCIPAUX
      MenuItem(id: '6', name: 'Pizza Royale', price: 9500, category: 'Plats'),
      MenuItem(id: '7', name: 'Pizza 4 Fromages', price: 9000, category: 'Plats'),
      MenuItem(id: '8', name: 'Pizza Végétarienne', price: 8500, category: 'Plats'),
      MenuItem(id: '9', name: 'Poulet Braisé', price: 7500, category: 'Plats'),
      MenuItem(id: '10', name: 'Poisson Grillé', price: 8000, category: 'Plats'),

      // 🥗 ENTRÉES
      MenuItem(id: '11', name: 'Salade Verte', price: 3500, category: 'Entrées'),
      MenuItem(id: '12', name: 'Salade Niçoise', price: 4500, category: 'Entrées'),
      MenuItem(id: '13', name: 'Soupe du Jour', price: 3000, category: 'Entrées'),

      // 🥤 BOISSONS
      MenuItem(id: '14', name: 'Coca-Cola', price: 1500, category: 'Boissons'),
      MenuItem(id: '15', name: 'Jus d\'Orange', price: 2000, category: 'Boissons'),
      MenuItem(id: '16', name: 'Eau Plate', price: 1000, category: 'Boissons'),

      // 🍰 DESSERTS
      MenuItem(id: '17', name: 'Tiramisu', price: 3500, category: 'Desserts'),
      MenuItem(id: '18', name: 'Glace Vanille', price: 2500, category: 'Desserts'),
    ];

    print('Début de l\'initialisation du menu...');

    for (var item in allItems) {
      try {
        await menuService.addMenuItem(item);
        print('✅ Article ajouté: ${item.name}');
      } catch (e) {
        print('❌ Erreur avec ${item.name}: $e');
      }
      await Future.delayed(Duration(milliseconds: 100)); // Évite les surcharges
    }

    print('Initialisation du menu terminée!');
  }
}