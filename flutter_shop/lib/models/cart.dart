// /lib/models/cart.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_shop/models/catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartModel extends ChangeNotifier {
  static const _cartKey = 'cart_items';

  late CatalogModel _catalog;
  final List<int> _itemIds = [];

  CartModel() {
    // Panggil fungsi untuk memuat data keranjang saat CartModel dibuat.
    _loadCart();
  }

  CatalogModel get catalog => _catalog;

  set catalog(CatalogModel newCatalog) {
    _catalog = newCatalog;
    notifyListeners();
  }

  List<Item> get items => _itemIds.map((id) => _catalog.getById(id)).toList();
  int get totalPrice => items.fold(0, (total, current) => total + current.price);

  void add(Item item) {
    _itemIds.add(item.id);
    _saveCart(); // Simpan state setiap kali item ditambahkan.
    notifyListeners();
  }

  void remove(Item item) {
    _itemIds.remove(item.id);
    _saveCart(); // Simpan state setiap kali item dihapus.
    notifyListeners();
  }

  // Fungsi untuk menyimpan _itemIds ke SharedPreferences
  Future<void> _saveCart() async {
    final prefs = await SharedPreferences.getInstance();
    // SharedPreferences tidak bisa menyimpan List<int>, jadi kita ubah ke List<String>
    final List<String> stringIds = _itemIds.map((id) => id.toString()).toList();
    await prefs.setStringList(_cartKey, stringIds);
  }

  // Fungsi untuk memuat _itemIds dari SharedPreferences
  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? stringIds = prefs.getStringList(_cartKey);
    if (stringIds != null) {
      // Ubah kembali dari List<String> ke List<int>
      _itemIds.clear();
      _itemIds.addAll(stringIds.map((id) => int.parse(id)));
    }
    // Beri tahu listener bahwa data sudah dimuat agar UI di-update
    notifyListeners();
  }
}