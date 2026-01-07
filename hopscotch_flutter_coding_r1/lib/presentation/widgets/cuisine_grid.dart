import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../screens/filtered_meals_screen.dart';
import 'package:hopscotch_flutter_coding_r1/core/constants/app_strings.dart';
import '../providers/home_provider.dart';

class CuisineGrid extends ConsumerWidget {
  const CuisineGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuisineMealsAsync = ref.watch(cousineProvider);

    return cuisineMealsAsync.when(
      data: (cuisines) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.cuisineSection,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                childAspectRatio: 0.9,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                padding: EdgeInsets.zero,
                children: List.generate(cuisines.length, (index) {
                  final cuisine = cuisines[index];
                  return GestureDetector(
                    onTap: () => _navigateToDetails(context, cuisine.name),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: CachedNetworkImage(
                              imageUrl: cuisine.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB71C1C)),
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: const Icon(
                                  Icons.restaurant,
                                  color: Color(0xFF757575),
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Text(
                            cuisine.name.isNotEmpty ? cuisine.name : AppStrings.noName,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF212121),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
        ],
      ),
      loading: () => const SizedBox(
        height: 120,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB71C1C)),
            strokeWidth: 3,
          ),
        ),
      ),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          AppStrings.failedToLoadCuisine + error.toString(),
          style: TextStyle(color: Colors.red[700]),
        ),
      ),
    );
  }

  void _navigateToDetails(BuildContext context, String cuisineId) {
    final query = cuisineId;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FilteredMealsScreen(
          query: query,
          filterType: FilterType.cuisine,
          title: query,
        ),
      ),
    );
  }
}
