import 'package:gestion/models/brand.dart';
import 'package:gestion/models/category.dart';
import 'package:gestion/models/movement.dart';
import 'package:gestion/models/product.dart';
import 'package:gestion/models/user.dart';

class MovementDetail {
  final Movement movement;
  final Product? product;
  final User? user;
  final Category? category;
  final Brand? brand;

  MovementDetail({
    required this.movement,
    this.product,
    this.user,
    this.category,
    this.brand,
  });
}
