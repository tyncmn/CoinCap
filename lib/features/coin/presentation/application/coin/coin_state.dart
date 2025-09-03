part of 'coin_cubit.dart';

@immutable
sealed class CoinState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CoinInitial extends CoinState {}

final class CoinLoading extends CoinState {}

final class CoinLoadingMore extends CoinState {
  final List<CoinModel> currentCoins;

  CoinLoadingMore(this.currentCoins);

  @override
  List<Object?> get props => [currentCoins];
}

final class CoinLoaded extends CoinState {
  final List<CoinModel> coins;
  final bool hasReachedMax;
  final int currentPage;
  final bool isRefreshing;

  CoinLoaded({
    required this.coins,
    this.hasReachedMax = false,
    this.currentPage = 1,
    this.isRefreshing = false,
  });

  CoinLoaded copyWith({
    List<CoinModel>? coins,
    bool? hasReachedMax,
    int? currentPage,
    bool? isRefreshing,
  }) {
    return CoinLoaded(
      coins: coins ?? this.coins,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [coins, hasReachedMax, currentPage, isRefreshing];
}

final class CoinError extends CoinState {
  final String message;
  final List<CoinModel>? currentCoins;

  CoinError(this.message, {this.currentCoins});

  @override
  List<Object?> get props => [message, currentCoins];
}
