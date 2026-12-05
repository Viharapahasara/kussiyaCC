import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kussiya/services/image_engine_service.dart';

typedef KitchenItem = ({String id, String name, String qty, String category, String? imageUrl});
typedef GroceryItem = ({String id, String name, String qty, bool done});
typedef KitchenCategory = ({String id, String name, String? imageUrl});

class PantryService extends ChangeNotifier {
  PantryService._();
  static final instance = PantryService._();

  static const defaultCategories = ['Vegetables', 'Dairy & Meat', 'Spices', 'Grains & Dhal'];

  final _db = FirebaseFirestore.instance;
  StreamSubscription? _kitchenSub;
  StreamSubscription? _grocerySub;
  StreamSubscription? _catSub;

  List<KitchenItem> kitchenItems = [];
  List<GroceryItem> groceryItems = [];
  List<KitchenCategory> customCategories = [];

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  void startListening() {
    final uid = _uid;
    if (uid == null) return;
    _kitchenSub?.cancel();
    _grocerySub?.cancel();
    _catSub?.cancel();

    _kitchenSub = _db
        .collection('users')
        .doc(uid)
        .collection('kitchen')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      kitchenItems = snap.docs
          .map((d) => (
                id: d.id,
                name: (d.data()['name'] ?? '') as String,
                qty: (d.data()['qty'] ?? '') as String,
                category: (d.data()['category'] ?? 'Vegetables') as String,
                imageUrl: d.data()['imageUrl'] as String?,
              ))
          .toList();
      notifyListeners();
    });

    _grocerySub = _db
        .collection('users')
        .doc(uid)
        .collection('grocery')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      groceryItems = snap.docs
          .map((d) => (
                id: d.id,
                name: (d.data()['name'] ?? '') as String,
                qty: (d.data()['qty'] ?? '') as String,
                done: d.data()['done'] == true,
              ))
          .toList();
      notifyListeners();
    });

    _catSub = _db
        .collection('users')
        .doc(uid)
        .collection('categories')
        .orderBy('createdAt')
        .snapshots()
        .listen((snap) {
      customCategories = snap.docs
          .map((d) => (
                id: d.id,
                name: (d.data()['name'] ?? '') as String,
                imageUrl: d.data()['imageUrl'] as String?,
              ))
          .toList();
      notifyListeners();
    });
  }

  void stopListening() {
    _kitchenSub?.cancel();
    _grocerySub?.cancel();
    _catSub?.cancel();
    kitchenItems = [];
    groceryItems = [];
    customCategories = [];
    notifyListeners();
  }

 Future<void> addCategory(String name) async {
    final uid = _uid;
    if (uid == null || name.trim().isEmpty) return;

    // 1. ක්ෂණිකව Firestore එකට දානවා (UI එකේ එවෙලෙම පේනවා)
    final docRef = await _db.collection('users').doc(uid).collection('categories').add({
      'name': name.trim(),
      'imageUrl': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. හිමීට background එකෙන් image එක හොයලා update කරනවා
    ImageEngineService.instance.findImageUrl(name).then((img) {
      if (img != null) docRef.update({'imageUrl': img});
    });
  }

  Future<void> addKitchenItem(String name, String qty, String category) async {
    final uid = _uid;
    if (uid == null || name.trim().isEmpty) return;

    // 1. ක්ෂණිකව Firestore එකට දානවා
    final docRef = await _db.collection('users').doc(uid).collection('kitchen').add({
      'name': name.trim(),
      'qty': qty.trim().isEmpty ? '1' : qty.trim(),
      'category': category,
      'imageUrl': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Background එකෙන් image එක හොයලා update කරනවා
    ImageEngineService.instance.findImageUrl(name).then((img) {
      if (img != null) docRef.update({'imageUrl': img});
    });
  }

  Future<void> deleteKitchenItem(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('kitchen').doc(id).delete();
  }

  Future<void> updateKitchenItemQty(String id, String newQty) async {
    final uid = _uid;
    if (uid == null || newQty.trim().isEmpty) return;
    await _db.collection('users').doc(uid).collection('kitchen').doc(id).update({
      'qty': newQty.trim(),
    });
  }

  /// Use (අඩු කරනවා) හෝ Add (වැඩි කරනවා) — උදා: "500g" වලින් 200 use කළොත් "300g" වෙනවා
  Future<void> adjustKitchenItemQty(KitchenItem item, double delta) async {
    final match = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$').firstMatch(item.qty.trim());
    if (match == null) return;

    final current = double.tryParse(match.group(1)!) ?? 0;
    final unit = match.group(2) ?? '';
    final updated = (current + delta).clamp(0, 999999);
    final formatted = updated % 1 == 0 ? updated.toInt().toString() : updated.toStringAsFixed(1);

    await updateKitchenItemQty(item.id, '$formatted$unit');
  }

  Future<void> addGroceryItem(String name, {String qty = '1'}) async {
    final uid = _uid;
    if (uid == null || name.trim().isEmpty) return;
    await _db.collection('users').doc(uid).collection('grocery').add({
      'name': name.trim(),
      'qty': qty.trim(),
      'done': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> toggleGrocery(String id, bool done) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('grocery').doc(id).update({'done': done});
  }

  Future<void> moveBoughtToKitchen() async {
    final uid = _uid;
    if (uid == null) return;
    final bought = groceryItems.where((i) => i.done).toList();
    if (bought.isEmpty) return;

    final userDoc = _db.collection('users').doc(uid);
    final batch = _db.batch();
    for (final item in bought) {
      batch.set(userDoc.collection('kitchen').doc(), {
        'name': item.name,
        'qty': item.qty,
        'category': 'Grains & Dhal',
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.delete(userDoc.collection('grocery').doc(item.id));
    }
    await batch.commit();
  }

  /// Custom category එකයි ඒක ඇතුළේ තියෙන items ටිකයි delete කරනවා
Future<void> deleteCategory(String categoryId, String categoryName) async {
  final uid = _uid;
  if (uid == null) return;
  final userDoc = _db.collection('users').doc(uid);
  final batch = _db.batch();

  batch.delete(userDoc.collection('categories').doc(categoryId));
  for (final item in kitchenItems.where((i) => i.category == categoryName)) {
    batch.delete(userDoc.collection('kitchen').doc(item.id));
  }
  await batch.commit();
}

/// Local image cache clear කරලා Firestore server එකෙන්ම අලුත් data sync කරනවා
  Future<void> refresh() async {
    await ImageEngineService.instance.clearLocalCache();
    startListening();
  }



}