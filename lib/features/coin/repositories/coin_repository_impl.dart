import 'package:coincap/features/coin/data_sources/coin_data_source.dart';
import 'package:coincap/features/coin/models/coin_model.dart';
import 'package:coincap/features/coin/repositories/coin_repository.dart';

class CoinRepositoryImpl implements CoinRepository {
  final CoinDataSource _dataSource;

  CoinRepositoryImpl(this._dataSource);

  @override
  Future<List<CoinModel>> getCoins({int limit = 15, int offset = 0}) {
    return _dataSource.getCoins(limit: limit, offset: offset);
  }
}
