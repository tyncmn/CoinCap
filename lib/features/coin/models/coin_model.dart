import 'dart:ui';

class CoinModel {
  final String id;
  final String name;
  final String price;
  final Color? color;

  CoinModel({
    required this.id,
    required this.name,
    required this.price,
    this.color,
  });

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] as String,
      name: json['name'] as String,
      price: double.parse((json['priceUsd'] as String)).toStringAsFixed(2),
    );
  }

  CoinModel copyWith({String? id, String? name, String? price, Color? color}) {
    return CoinModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      color: color ?? this.color,
    );
  }
}
