import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> oncategorySelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.oncategorySelected,
    required this.selectedCategory,
  });

  @override  
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: 
          categories.map((category) {
            return Padding(
              padding: const EdgeInsets.only(right: 0),
              child: ChoiceChip(label: Text(category), 
              selected: selectedCategory == category,
              onSelected: (selected) {
                if (selected) {
                  oncategorySelected(category);
                }
              },
            ),
          );
          
          }).toList(),
      ),
    );
  }

}