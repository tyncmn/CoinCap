import 'package:coincap/config/dependencies.dart';
import 'package:coincap/features/coin/presentation/pages/coin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => Dependencies.coinCubit,
      child: MaterialApp(
        title: 'CoinCap',
        home: CoinPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
