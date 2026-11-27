import 'package:equatable/equatable.dart';

class Lab12Product extends Equatable {
  const Lab12Product({
    required this.id,
    required this.name,
    required this.price,
    required this.icon,
  });

  final int id;
  final String name;
  final double price;
  final String icon;

  @override
  List<Object?> get props => [id, name, price, icon];
}

const lab12Products = <Lab12Product>[
  Lab12Product(id: 1, name: 'Classic Sneakers', price: 59.99, icon: '👟'),
  Lab12Product(id: 2, name: 'Sport Backpack', price: 39.50, icon: '🎒'),
  Lab12Product(id: 3, name: 'Wireless Headphones', price: 85.00, icon: '🎧'),
  Lab12Product(id: 4, name: 'Running Jacket', price: 74.25, icon: '🧥'),
];
