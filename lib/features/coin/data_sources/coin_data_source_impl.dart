import 'package:coincap/core/api/api_client.dart';
import 'package:coincap/core/constants/network_constants.dart';
import 'package:coincap/features/coin/data_sources/coin_data_source.dart';
import 'package:coincap/features/coin/models/coin_model.dart';

class CoinDataSourceImpl implements CoinDataSource {
  final ApiClient _apiClient;
  CoinDataSourceImpl(this._apiClient);

  @override
  Future<List<CoinModel>> getCoins({int limit = 15, int offset = 0}) async {
    try {
      final response = await _apiClient.dio.get(
        NetworkConstants.assetsEndpoint,
        queryParameters: {
          NetworkConstants.limitParam: limit,
          NetworkConstants.offsetParam: offset,
        },
      );
      final List<dynamic> data = response.data['data'];
      return data.map((coin) => CoinModel.fromJson(coin)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
