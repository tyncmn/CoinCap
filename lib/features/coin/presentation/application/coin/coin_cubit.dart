import 'dart:math';

import 'package:coincap/features/coin/repositories/coin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:coincap/features/coin/models/coin_model.dart';

part 'coin_state.dart';

class CoinCubit extends Cubit<CoinState> {
  final CoinRepository _repository;
  final Random _random = Random();

  static const int _pageSize = 15;

  CoinCubit(this._repository) : super(CoinInitial());

  Color _generateRandomColor() {
    return Color.fromARGB(
      255,
      _random.nextInt(256),
      _random.nextInt(256),
      _random.nextInt(256),
    );
  }

  Future<void> fetchCoins() async {
    emit(CoinLoading());
    try {
      final coins = await _repository.getCoins(limit: _pageSize, offset: 0);

      final coinsWithColors = coins.map((coin) {
        return coin.copyWith(color: _generateRandomColor());
      }).toList();

      emit(
        CoinLoaded(
          coins: coinsWithColors,
          hasReachedMax: coins.length < _pageSize,
          currentPage: 1,
        ),
      );
    } catch (e) {
      emit(CoinError(e.toString()));
    }
  }

  Future<void> loadMoreCoins() async {
    final currentState = state;
    if (currentState is! CoinLoaded ||
        currentState is CoinLoadingMore ||
        currentState.hasReachedMax) {
      return;
    }

    emit(CoinLoadingMore(currentState.coins));

    try {
      final nextPage = currentState.currentPage + 1;
      final offset = (nextPage - 1) * _pageSize;

      final newCoins = await _repository.getCoins(
        limit: _pageSize,
        offset: offset,
      );

      final newCoinsWithColors = newCoins.map((coin) {
        return coin.copyWith(color: _generateRandomColor());
      }).toList();

      final allCoins = [...currentState.coins, ...newCoinsWithColors];

      emit(
        CoinLoaded(
          coins: allCoins,
          hasReachedMax: newCoins.length < _pageSize,
          currentPage: nextPage,
        ),
      );
    } catch (e) {
      emit(CoinError(e.toString(), currentCoins: currentState.coins));
    }
  }

  Future<void> refreshCoins() async {
    final currentState = state;
    if (currentState is CoinLoaded) {
      emit(currentState.copyWith(isRefreshing: true));
    }

    try {
      final coins = await _repository.getCoins(limit: _pageSize, offset: 0);

      final coinsWithColors = coins.map((coin) {
        return coin.copyWith(color: _generateRandomColor());
      }).toList();

      emit(
        CoinLoaded(
          coins: coinsWithColors,
          hasReachedMax: coins.length < _pageSize,
          currentPage: 1,
          isRefreshing: false,
        ),
      );
    } catch (e) {
      if (currentState is CoinLoaded) {
        emit(currentState.copyWith(isRefreshing: false));
        emit(CoinError(e.toString(), currentCoins: currentState.coins));
      } else {
        emit(CoinError(e.toString()));
      }
    }
  }

  void reset() {
    emit(CoinInitial());
  }
}
