import 'package:coincap/core/utils/debouncer.dart';
import 'package:coincap/features/coin/presentation/application/coin/coin_cubit.dart';
import 'package:coincap/features/coin/presentation/widgets/coins_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

class CoinPage extends StatefulWidget {
  const CoinPage({super.key});

  @override
  State<CoinPage> createState() => _CoinPageState();
}

class _CoinPageState extends State<CoinPage> {
  late final ScrollController _scrollController;
  late final Debouncer _debouncer;

  final BehaviorSubject<bool> _isActionBlockedSubject =
      BehaviorSubject<bool>.seeded(false);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _debouncer = Debouncer(delay: const Duration(seconds: 2));
    _fetchInitialCoins();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _debouncer.dispose();
    _isActionBlockedSubject.close();
    super.dispose();
  }

  void _fetchInitialCoins() {
    context.read<CoinCubit>().fetchCoins();
  }

  void _onScroll() {
    if (_isNearBottom && !_isLoading && !_isActionBlockedSubject.value) {
      _blockAction();
      context.read<CoinCubit>().loadMoreCoins();
    }
  }

  void _blockAction() {
    _isActionBlockedSubject.add(true);

    _debouncer.call(() {
      if (!_isActionBlockedSubject.isClosed) {
        _isActionBlockedSubject.add(false);
      }
    });
  }

  bool get _isNearBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.97);
  }

  bool get _isLoading {
    final state = context.read<CoinCubit>().state;
    return state is CoinLoading || state is CoinLoadingMore;
  }

  Future<void> _onRefresh() async {
    if (_isActionBlockedSubject.value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait before refreshing again'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    _blockAction();
    await context.read<CoinCubit>().refreshCoins();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: BlocBuilder<CoinCubit, CoinState>(
            builder: (context, state) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: CustomScrollView(
                  controller: _scrollController,
                  slivers: [_buildContent(state)],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(CoinState state) {
    return switch (state) {
      CoinInitial() => _buildInitialState(),
      CoinLoading() => _buildLoadingState(),
      CoinLoaded() => _buildLoadedState(state),
      CoinLoadingMore() => _buildLoadingMoreState(state),
      CoinError() => _buildErrorState(state),
    };
  }

  Widget _buildInitialState() {
    return const SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.monetization_on, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Welcome to CoinCap',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8),
            Text(
              'Pull down to refresh and load coins',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const SliverFillRemaining(
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildLoadedState(CoinLoaded state) {
    return SliverMainAxisGroup(
      slivers: [
        if (state.isRefreshing) _buildRefreshIndicator(),
        CoinsList(coins: state.coins),
        if (!state.hasReachedMax) _buildLoadMoreIndicator(),
        if (state.hasReachedMax) _buildEndIndicator(),
      ],
    );
  }

  Widget _buildLoadingMoreState(CoinLoadingMore state) {
    return SliverMainAxisGroup(
      slivers: [
        CoinsList(coins: state.currentCoins),
        _buildLoadMoreIndicator(),
      ],
    );
  }

  Widget _buildErrorState(CoinError state) {
    if (state.currentCoins != null && state.currentCoins!.isNotEmpty) {
      return SliverMainAxisGroup(
        slivers: [
          _buildErrorBanner(state.message),
          CoinsList(coins: state.currentCoins!),
        ],
      );
    }

    return SliverFillRemaining(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<bool>(
              stream: _isActionBlockedSubject.stream,
              builder: (context, snapshot) {
                final isBlocked = snapshot.data ?? false;
                return ElevatedButton.icon(
                  onPressed: isBlocked ? null : _fetchInitialCoins,
                  icon: const Icon(Icons.refresh),
                  label: Text(isBlocked ? 'Please wait...' : 'Retry'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRefreshIndicator() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      ),
    );
  }

  Widget _buildEndIndicator() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Colors.green[400],
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                'You\'ve reached the end!',
                style: TextStyle(
                  color: Colors.green[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.red[200]!),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red[600], size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Error loading more coins: $message',
                style: TextStyle(color: Colors.red[700], fontSize: 14),
              ),
            ),
            StreamBuilder<bool>(
              stream: _isActionBlockedSubject.stream,
              builder: (context, snapshot) {
                final isBlocked = snapshot.data ?? false;
                return TextButton(
                  onPressed: isBlocked
                      ? null
                      : () => context.read<CoinCubit>().loadMoreCoins(),
                  child: Text(isBlocked ? 'Wait...' : 'Retry'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
