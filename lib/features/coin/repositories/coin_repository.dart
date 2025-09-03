import 'package:coincap/features/coin/models/coin_model.dart';

abstract interface class CoinRepository {
  Future<List<CoinModel>> getCoins({int limit, int offset});
}
