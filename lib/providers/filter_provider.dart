import 'package:flutter/material.dart';

class FilterOptions {
  String sortBy;
  String? category;
  String? difficulty;
  double minRating;
  String? authorId;
  int? maxPrepTime;
  int? servings;
  int? year;
  int? month;

  FilterOptions({
    this.sortBy = 'Más reciente',
    this.category,
    this.difficulty,
    this.minRating = 0.0,
    this.authorId,
    this.maxPrepTime,
    this.servings,
    this.year,
    this.month,
  });


  bool get hasActiveFilters =>
      sortBy != 'Más reciente' ||
          category != null ||
          difficulty != null ||
          minRating > 0.0 ||
          authorId != null ||
          maxPrepTime != null ||
          servings != null ||
          year != null ||
          month != null;

  FilterOptions copyWith({
    String? sortBy,
    String? category,
    String? difficulty,
    double? minRating,
    String? authorId,
    int? maxPrepTime,
    int? servings,
    int? year,
    int? month,
  }) {
    return FilterOptions(
      sortBy: sortBy ?? this.sortBy,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      minRating: minRating ?? this.minRating,
      authorId: authorId ?? this.authorId,
      maxPrepTime: maxPrepTime ?? this.maxPrepTime,
      servings: servings ?? this.servings,
      year: year ?? this.year,
      month: month ?? this.month,
    );
  }
}

class FilterProvider with ChangeNotifier {
  FilterOptions _activeFilters = FilterOptions();


  List<String> _availableCategories = [];
  List<Map<String, String>> _availableAuthors = []; // { 'id': 'uid', 'name': 'displayName' }

  FilterOptions get activeFilters => _activeFilters;
  List<String> get availableCategories => _availableCategories;
  List<Map<String, String>> get availableAuthors => _availableAuthors;

  bool get isFilterActive => _activeFilters.hasActiveFilters;

  void updateFilters(FilterOptions newFilters) {
    _activeFilters = newFilters;
    notifyListeners();
  }

  void clearFilters() {
    _activeFilters = FilterOptions();
    notifyListeners();
  }

  void setAvailableCategories(List<String> categories) {
    _availableCategories = ['Todas', ...categories]; // Añadimos 'Todas'
    notifyListeners();
  }

  void setAvailableAuthors(List<Map<String, String>> authors) {
    _availableAuthors = [{'id': 'Todos', 'name': 'Todos los autores'}, ...authors]; // Añadimos 'Todos'
    notifyListeners();
  }
}