import 'package:coincap/core/api/api_client.dart';
import 'package:coincap/features/coin/data_sources/coin_data_source.dart';
import 'package:coincap/features/coin/data_sources/coin_data_source_impl.dart';
import 'package:coincap/features/coin/presentation/application/coin/coin_cubit.dart';
import 'package:coincap/features/coin/repositories/coin_repository.dart';
import 'package:coincap/features/coin/repositories/coin_repository_impl.dart';
import 'package:dio/dio.dart';

class Dependencies {
  static late final ApiClient _apiClient;
  static late final CoinDataSource _coinDataSource;
  static late final CoinRepository _coinRepository;
  static late final CoinCubit _coinCubit;

  static Future<void> init() async {
    _apiClient = ApiClient();

    _coinDataSource = CoinDataSourceImpl(_apiClient);
    _coinRepository = CoinRepositoryImpl(_coinDataSource);
    _coinCubit = CoinCubit(_coinRepository);
  }

  // Getters for dependencies
  static ApiClient get apiClient => _apiClient;
  static Dio get dio => _apiClient.dio;
  static CoinDataSource get coinDataSource => _coinDataSource;
  static CoinRepository get coinRepository => _coinRepository;
  static CoinCubit get coinCubit => _coinCubit;
}
