
import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../data/fake_recipe_repository.dart';
import '../widgets/recipe_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FakeRecipeRepository repository = FakeRecipeRepository();

  late Future<List<Recipe>> recipesFuture;

  String selectedDifficulty = 'Բոլորը';

  @override
  void initState() {
    super.initState();
    recipesFuture = repository.fetchRecipes();
  }

  void loadRecipes() {
    setState(() {
      recipesFuture = repository.fetchRecipes();
    });
  }

  Future<void> refreshRecipes() async {
    final newFuture = repository.fetchRecipes();

    setState(() {
      recipesFuture = newFuture;
    });

    await newFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes App 🍽️'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Recipe>>(
        future: recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Սխալ տեղի ունեցավ',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadRecipes,
                    child: const Text('Կրկին փորձել'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Բաղադրատոմսեր չկան'),
            );
          }

          final recipes = snapshot.data!;

          final filteredRecipes = selectedDifficulty == 'Բոլորը'
              ? recipes
              : recipes
                  .where(
                    (recipe) =>
                        recipe.difficulty == selectedDifficulty,
                  )
                  .toList();

          return RefreshIndicator(
            onRefresh: refreshRecipes,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      'Բոլորը',
                      'Easy',
                      'Medium',
                    ].map((difficulty) {
                      return ChoiceChip(
                        label: Text(difficulty),
                        selected: selectedDifficulty == difficulty,
                        onSelected: (selected) {
                          setState(() {
                            selectedDifficulty = difficulty;
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),

                if (filteredRecipes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: Text(
                        'Այս կատեգորիայում բաղադրատոմսեր չկան',
                      ),
                    ),
                  ),

                ...filteredRecipes.map((recipe) {
                  return RecipeTile(recipe: recipe);
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
