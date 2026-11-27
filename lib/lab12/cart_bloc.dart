import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'lab12_product.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class AddProductEvent extends CartEvent {
  const AddProductEvent(this.product);
  final Lab12Product product;
  @override
  List<Object?> get props => [product];
}

class RemoveProductEvent extends CartEvent {
  const RemoveProductEvent(this.productId);
  final int productId;
  @override
  List<Object?> get props => [productId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

class CartLine extends Equatable {
  const CartLine({required this.product, required this.quantity});
  final Lab12Product product;
  final int quantity;
  double get subtotal => product.price * quantity;
  @override
  List<Object?> get props => [product, quantity];
}

/// Immutable snapshots; count is number of units, not number of unique items.
class CartState extends Equatable {
  CartState(List<CartLine> items)
      : items = List<CartLine>.unmodifiable(items),
        count = items.fold<int>(0, (sum, e) => sum + e.quantity),
        totalPrice = items.fold<double>(0, (sum, e) => sum + e.subtotal);

  final List<CartLine> items;
  final int count;
  final double totalPrice;

  @override
  List<Object?> get props => [items, count, totalPrice];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState(const [])) {
    on<AddProductEvent>((event, emit) {
      final next = [...state.items];
      final index = next.indexWhere((e) => e.product.id == event.product.id);
      if (index < 0) {
        next.add(CartLine(product: event.product, quantity: 1));
      } else {
        final entry = next[index];
        next[index] = CartLine(
          product: entry.product,
          quantity: entry.quantity + 1,
        );
      }
      emit(CartState(next));
    });

    on<RemoveProductEvent>((event, emit) {
      final next = [...state.items];
      final index = next.indexWhere((e) => e.product.id == event.productId);
      if (index < 0) return;
      final line = next[index];
      if (line.quantity <= 1) {
        next.removeAt(index);
      } else {
        next[index] = CartLine(product: line.product, quantity: line.quantity - 1);
      }
      emit(CartState(next));
    });

    on<ClearCartEvent>((event, emit) => emit(CartState(const [])));
  }
}
