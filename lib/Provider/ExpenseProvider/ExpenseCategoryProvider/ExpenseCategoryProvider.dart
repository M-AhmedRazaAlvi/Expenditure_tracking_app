import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../Services/SettingServices/AddCategoryDataBaseHelper/AddCategoryDatabaseHelper.dart';

class ExpenseCategoryProvider extends ChangeNotifier {
  String _searchQuery = '';
  String selectedIcon = "";
  List<IconItem> _allIcons = [];
  List<IconItem> _filteredIcons = [];
  List<Map<String, dynamic>> _categories = [];
  String selectedIconName = "";
  bool isLoading = false;
  bool isIconsLoaded = false;

  Future<void> loadIcons() async {
    isLoading = true;
    notifyListeners();
    final String response = await rootBundle.loadString('assets/icons/app_icons/icons_data.json');
    final List<dynamic> data = json.decode(response);
    _allIcons = data.map((json) => IconItem.fromJson(json)).toList();
    isLoading = false;
    isIconsLoaded = true;
    notifyListeners();
  }

  List<IconItem> get iconList => _searchQuery.isEmpty ? _allIcons : _filteredIcons;

  String get searchQuery => _searchQuery;

  set searchQuery(String value) {
    _searchQuery = value;
    filterIcons();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredIcons = [];
    notifyListeners();
  }

  void filterIcons() {
    if (_searchQuery.isEmpty) {
      _filteredIcons.clear();
    } else {
      _filteredIcons = _allIcons
          .where(
            (icon) => icon.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  void resetIcons() {
    _filteredIcons.clear();
    selectedIcon = "";
    selectedIconName = "";
    notifyListeners();
  }

  void updateSelectedIcon(String iconPath, String iconName) {
    selectedIcon = iconPath;
    selectedIconName = iconName;
    notifyListeners();
  }

  // ===================== CATEGORY MANAGEMENT =====================

  List<Map<String, dynamic>> get categories => _categories;

  /// Fetch all categories from local DB
  Future<void> loadCategories() async {
    _categories = await AddCategoryDatabaseHelper.fetchCategories();
    notifyListeners();
  }

  /// Add new category
  Future<void> addCategory(String title) async {
    if (selectedIcon.isEmpty || title.trim().isEmpty) return;

    await AddCategoryDatabaseHelper.insertCategory(title, selectedIcon);
    await loadCategories();
  }

  /// Add subcategory
  Future<void> addSubcategory(int categoryId, String name, String status) async {
    await AddCategoryDatabaseHelper.insertSubcategory(categoryId, name, status);
    await loadCategories();
  }

  /// Delete category
  Future<void> deleteCategory(int categoryId) async {
    await AddCategoryDatabaseHelper.deleteCategory(categoryId);
    await loadCategories();
  }

  /// Update category details
  Future<void> updateCategory(int categoryId, String newTitle, String newIcon) async {
    if (newTitle.trim().isEmpty || newIcon.trim().isEmpty) return;

    await AddCategoryDatabaseHelper.updateCategory(categoryId, newTitle, newIcon);
    await loadCategories();
  }

  /// Delete subcategory
  Future<void> deleteSubcategory(int categoryId, int subcategoryId) async {
    await AddCategoryDatabaseHelper.deleteSubcategory(subcategoryId);
    await loadCategories();
  }

  /// Get subcategories for a specific category
  List<Map<String, dynamic>> getSubcategories(String categoryName) {
    return categories.firstWhere(
      (category) => category["title"] == categoryName,
      orElse: () => {"subcategories": []},
    )["subcategories"];
  }
}

class IconItem {
  final String category;
  final String name;
  final String icon;

  IconItem({required this.category, required this.name, required this.icon});

  factory IconItem.fromJson(Map<String, dynamic> json) {
    return IconItem(
      category: json['category'],
      name: json['name'],
      icon: json['icon'],
    );
  }
}
