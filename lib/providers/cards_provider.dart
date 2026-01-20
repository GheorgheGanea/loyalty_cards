import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/loyalty_card.dart';

class CardsProvider extends ChangeNotifier {
  List<LoyaltyCard> _cards = [];
  String _searchQuery = '';
  static const String _storageKey = 'loyalty_cards';

  List<LoyaltyCard> get activeCards {
    var filtered = _cards.where((c) => !c.isDeleted).toList();
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    // Sort by usage count (most used first)
    filtered.sort((a, b) => b.usageCount.compareTo(a.usageCount));
    return filtered;
  }

  List<LoyaltyCard> get deletedCards =>
      _cards.where((c) => c.isDeleted).toList();

  String get searchQuery => _searchQuery;

  Future<void> loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final cardsString = prefs.getString(_storageKey);
    if (cardsString != null && cardsString.isNotEmpty) {
      _cards = LoyaltyCard.decode(cardsString);
      notifyListeners();
    }
  }

  Future<void> _saveCards() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, LoyaltyCard.encode(_cards));
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> addCard(LoyaltyCard card) async {
    _cards.add(card);
    await _saveCards();
    notifyListeners();
  }

  Future<void> deleteCard(String id) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index != -1) {
      _cards[index] = _cards[index].copyWith(isDeleted: true);
      await _saveCards();
      notifyListeners();
    }
  }

  Future<void> restoreCard(String id) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index != -1) {
      _cards[index] = _cards[index].copyWith(isDeleted: false);
      await _saveCards();
      notifyListeners();
    }
  }

  Future<void> permanentlyDeleteCard(String id) async {
    _cards.removeWhere((c) => c.id == id);
    await _saveCards();
    notifyListeners();
  }

  Future<void> incrementUsage(String id) async {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index != -1) {
      _cards[index] = _cards[index].copyWith(
        usageCount: _cards[index].usageCount + 1,
        lastUsed: DateTime.now(),
      );
      await _saveCards();
      notifyListeners();
    }
  }
}
