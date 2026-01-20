import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cards_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const LoyaltyCardsApp());
}

class LoyaltyCardsApp extends StatelessWidget {
  const LoyaltyCardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CardsProvider()..loadCards(),
      child: MaterialApp(
        title: 'Loyalty Cards',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          scaffoldBackgroundColor: Colors.grey[100],
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
