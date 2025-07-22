import 'package:flutter/material.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/modules/category/providers/category_provider.dart';
import 'package:movie_app/modules/category/screens/category_screen.dart';
import 'package:provider/provider.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CategoryProvider>(
      create:
          (context) => CategoryProvider(
            Provider.of<MovieProvider>(context, listen: false),
          ),
      child: const CategoryScreen(),
    );
  }
}
