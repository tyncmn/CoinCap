import 'package:coincap/features/coin/models/coin_model.dart';
import 'package:coincap/features/coin/presentation/widgets/coin_card.dart';
import 'package:flutter/material.dart';

class CoinsList extends StatelessWidget {
  final List<CoinModel> coins;
  const CoinsList({super.key, required this.coins});

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: coins.length,
      itemBuilder: (context, index) {
        final coin = coins[index];
        return CoinCard(
          cardColor: coin.color,
          coinName: coin.name,
          coinPrice: coin.price,
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 12),
    );
  }
}
