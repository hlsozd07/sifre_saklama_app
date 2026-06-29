import 'package:flutter/material.dart';
import '../../../../core/utils/database_service.dart';
import '../../data/models/password_model.dart';

class HomeProvider extends ChangeNotifier {
  List<Category> _categories = [];
  int _selectedCategoryIndex = -1;
  String _searchQuery = '';

  List<Category> get categories => _categories;
  int get selectedCategoryIndex => _selectedCategoryIndex;
  String get searchQuery => _searchQuery;

  Category? get currentCategory =>
      _categories.isNotEmpty && _selectedCategoryIndex >= 0
          ? _categories[_selectedCategoryIndex]
          : null;

  HomeProvider() {
    loadData();
  }

  void loadData() {
    final box = DatabaseService.getPasswordsBox();
    _categories = box.values.toList();
    if (_categories.isNotEmpty) {
      _selectedCategoryIndex = 0;
    } else {
      _selectedCategoryIndex = -1;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(int index) {
    _selectedCategoryIndex = index;
    notifyListeners();
  }

  List<Map<String, dynamic>> get searchResults {
    final query = _searchQuery.toLowerCase();
    List<Map<String, dynamic>> results = [];
    for (var cat in _categories) {
      for (var plat in cat.platforms) {
        if (plat.title.toLowerCase().contains(query) ||
            plat.accounts.any((acc) => acc.username.toLowerCase().contains(query))) {
          results.add({'category': cat, 'platform': plat});
        }
      }
    }
    return results;
  }

  void addOrUpdateCategory(Category category) {
    final box = DatabaseService.getPasswordsBox();
    if (!category.isInBox) {
      box.add(category);
    } else {
      category.save();
    }
    loadData();
  }

  void deletePlatform(Category category, PlatformItem platform) {
    category.platforms.remove(platform);
    category.save();
    loadData();
  }

  void deleteAccount(Category category, PlatformItem platform, AccountInfo account) {
    platform.accounts.remove(account);
    if (platform.accounts.isEmpty) {
      category.platforms.remove(platform);
    }
    category.save();
    loadData();
  }
}
