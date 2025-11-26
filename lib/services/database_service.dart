import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestion/models/asset.dart';
import 'package:gestion/models/brand.dart';
import 'package:gestion/models/category.dart';
import 'package:gestion/models/company.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/movement_detail.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/models/user.dart';
import 'package:rxdart/rxdart.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- STREAMS ---

  Stream<Company> getCompanyStream() {
    return _db.collection('company').doc('settings').snapshots().map((doc) {
      if (doc.exists) {
        return Company.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>);
      } else {
        return Company(id: 'settings', defaultLowStockThreshold: 10);
      }
    });
  }

  Stream<List<Product>> getProductsStream() {
    return _db.collection('products').snapshots().map((snapshot) => snapshot.docs
        .map((doc) => Product.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>))
        .toList());
  }

  Stream<List<Category>> getCategoriesStream() {
    return _db.collection('categories').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Category.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList());
  }

  Stream<List<Brand>> getBrandsStream() {
    return _db.collection('brands').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Brand.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList());
  }

  Stream<List<Movement>> getMovementsStream({DateTime? startDate, DateTime? endDate}) {
    Query query = _db.collection('movements').orderBy('fechaMovimiento', descending: true);
    if (startDate != null) {
      query = query.where('fechaMovimiento', isGreaterThanOrEqualTo: startDate);
    }
    if (endDate != null) {
      query = query.where('fechaMovimiento', isLessThanOrEqualTo: endDate);
    }
    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Movement.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>)).toList());
  }

  Stream<List<Asset>> getAssetsStream({String? assignedTo}) {
    Query query = _db.collection('assets');
    if (assignedTo != null) {
      query = query.where('usuarioAsignadoId', isEqualTo: assignedTo);
    }
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => Asset.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>))
        .toList());
  }

  Stream<List<User>> getUsersStream() {
    return _db.collection('users').snapshots().map((snapshot) => snapshot.docs
        .map((doc) => User.fromFirestore(doc as DocumentSnapshot<Map<String, dynamic>>))
        .toList());
  }

  Stream<List<MovementDetail>> getMovementDetailsStream({
    String? productId,
    String? userId,
    String? categoryId,
    String? brandId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return Rx.combineLatest5(
      getMovementsStream(startDate: startDate, endDate: endDate),
      getProductsStream(),
      getUsersStream(),
      getCategoriesStream(),
      getBrandsStream(),
      (List<Movement> movements, List<Product> products, List<User> users, List<Category> categories, List<Brand> brands) {
        
        final productMap = {for (var p in products) p.id: p};
        final userMap = {for (var u in users) u.id: u};
        final categoryMap = {for (var c in categories) c.id: c};
        final brandMap = {for (var b in brands) b.id: b};

        List<Movement> filteredMovements = movements;

        if (productId != null && productId.isNotEmpty) {
          filteredMovements = filteredMovements.where((m) => m.productoId == productId).toList();
        }
        if (userId != null && userId.isNotEmpty) {
          filteredMovements = filteredMovements.where((m) => m.usuarioId == userId).toList();
        }
        if (categoryId != null && categoryId.isNotEmpty) {
          filteredMovements = filteredMovements.where((m) => productMap[m.productoId]?.categoriaId == categoryId).toList();
        }
        if (brandId != null && brandId.isNotEmpty) {
          filteredMovements = filteredMovements.where((m) => productMap[m.productoId]?.marcaId == brandId).toList();
        }

        return filteredMovements.map((movement) {
          final product = productMap[movement.productoId];
          return MovementDetail(
            movement: movement,
            product: product,
            user: userMap[movement.usuarioId],
            category: product != null ? categoryMap[product.categoriaId] : null,
            brand: product != null ? brandMap[product.marcaId] : null,
          );
        }).toList();
      },
    );
  }

  // --- OPERACIONES CRUD ---

  Future<void> updateCompany(Map<String, dynamic> data) {
    return _db.collection('company').doc('settings').set(data, SetOptions(merge: true));
  }

  Future<void> addProduct(Product product) {
    return _db.collection('products').add(product.toFirestore());
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) {
    return _db.collection('products').doc(id).update(data);
  }

  Future<void> deleteProduct(String id) {
    return _db.collection('products').doc(id).delete();
  }

  Future<void> addAsset(Asset asset) {
    return _db.collection('assets').add(asset.toFirestore());
  }

  Future<void> updateAsset(String id, Map<String, dynamic> data) {
    return _db.collection('assets').doc(id).update(data);
  }

  Future<void> addMovement(Movement movement) {
    return _db.collection('movements').add(movement.toFirestore());
  }
  
  Future<void> updateMovementStatus(String movementId, MovementStatus status) {
    return _db.collection('movements').doc(movementId).update({
      'estado': status.toString().split('.').last,
    });
  }

  Future<void> approveMovement(Movement movement) async {
    await _db.runTransaction((transaction) async {
      final productRef = _db.collection('products').doc(movement.productoId);
      final movementRef = _db.collection('movements').doc(movement.id);

      final productSnapshot = await transaction.get(productRef);
      if (!productSnapshot.exists) throw Exception("El producto no existe!");

      final currentQuantity = productSnapshot.data()!['cantidad'] as int;
      final newQuantity = movement.tipoMovimiento == MovementType.entrada
          ? currentQuantity + movement.cantidad
          : currentQuantity - movement.cantidad;

      if (newQuantity < 0) throw Exception("Stock insuficiente para aprobar esta salida.");

      transaction.update(productRef, {'cantidad': newQuantity});
      transaction.update(movementRef, {'estado': MovementStatus.aprobado.toString().split('.').last});
    });
  }
}
