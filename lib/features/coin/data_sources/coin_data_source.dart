import 'package:coincap/features/coin/models/coin_model.dart';

abstract interface class CoinDataSource {
  Future<List<CoinModel>> getCoins({int limit = 15, int offset = 0});
}
