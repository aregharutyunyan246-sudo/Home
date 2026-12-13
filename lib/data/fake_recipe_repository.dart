
import 'dart:async';
import 'dart:math';

import '../models/recipe.dart';

class FakeRecipeRepository {
  final List<Recipe> _recipes = [
    const Recipe(
      id: 1,
      name: 'Pizza',
      cuisine: 'Italian',
      cookTimeMinutes: 30,
      difficulty: 'Easy',
      rating: 4.8,
    ),
    const Recipe(
      id: 2,
      name: 'Sushi',
      cuisine: 'Japanese',
      cookTimeMinutes: 45,
      difficulty: 'Medium',
      rating: 4.9,
    ),
    const Recipe(
      id: 3,
      name: 'Pasta',
      cuisine: 'Italian',
      cookTimeMinutes: 20,
      difficulty: 'Easy',
      rating: 4.5,
    ),
    const Recipe(
      id: 4,
      name: 'Burger',
      cuisine: 'American',
      cookTimeMinutes: 25,
      difficulty: 'Easy',
      rating: 4.6,
    ),
    const Recipe(
      id: 5,
      name: 'Ramen',
      cuisine: 'Japanese',
      cookTimeMinutes: 50,
      difficulty: 'Medium',
      rating: 4.7,
    ),
    const Recipe(
      id: 6,
      name: 'Lasagna',
      cuisine: 'Italian',
      cookTimeMinutes: 60,
      difficulty: 'Medium',
      rating: 4.9,
    ),
  ];

  Future<List<Recipe>> fetchRecipes() async {
    await Future.delayed(const Duration(seconds: 2));

    if (Random().nextInt(3) == 0) {
      throw Exception('Չհաջողվեց բեռնել բաղադրատոմսերը');
    }

    return _recipes;
  }
}
