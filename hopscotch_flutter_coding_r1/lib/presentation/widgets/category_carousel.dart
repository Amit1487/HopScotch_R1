import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:hopscotch_flutter_coding_r1/core/constants/app_strings.dart';
import '../../domain/entities/category.dart';
import '../providers/home_provider.dart';
import '../screens/filtered_meals_screen.dart';

class CategoryCarousel extends ConsumerStatefulWidget {
  const CategoryCarousel({Key? key}) : super(key: key);

  @override
  ConsumerState<CategoryCarousel> createState() => _CategoryCarouselState();
}

class _CategoryCarouselState extends ConsumerState<CategoryCarousel> {
  int currentCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return categoriesAsync.when(
      data: (categories) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            AppStrings.categorySection,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
          ),
          const SizedBox(height: 16),

            SizedBox(
              height: 260,
              child: CarouselSlider.builder(
                itemCount: 1, // will compute pages dynamically below
                itemBuilder: (context, _, __) {
                  return LayoutBuilder(builder: (context, constraints) {
                    // Determine how many rows fit based on available height.
                    // Approximate per-item height (image + spacing + text)
                    const double perItemApproxHeight = 110.0;
                    const int columns = 4;
                    final maxHeight = constraints.maxHeight.isFinite && constraints.maxHeight > 0
                        ? constraints.maxHeight
                        : 260.0;
                    final int rows = (maxHeight / perItemApproxHeight).floor().clamp(1, 6);
                    final int itemsPerPage = columns * rows;

                    // Build pages (split categories into pages of itemsPerPage)
                    final pageCount = (categories.length / itemsPerPage).ceil().clamp(1, categories.length);

                    return PageView.builder(
                      itemCount: pageCount,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          currentCategoryIndex = index;
                        });
                      },
                      itemBuilder: (ctx, pageIndex) {
                        final startIndex = pageIndex * itemsPerPage;
                        return GridView.count(
                          crossAxisCount: columns,
                          crossAxisSpacing: 19,
                          mainAxisSpacing: 19,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: List.generate(itemsPerPage, (gridIndex) {
                            final categoryIndex = startIndex + gridIndex;
                            if (categoryIndex < categories.length) {
                              return CategoryItem(
                                category: categories[categoryIndex],
                                onTap: () => _navigateToCategory(
                                    context, categories[categoryIndex].name),
                              );
                            } else {
                              return const SizedBox();
                            }
                          }),
                        );
                      },
                    );
                  });
                },
                options: CarouselOptions(
                  height: 260,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: false,
                  autoPlay: false,
                ),
              ),
            ),

          // progress dots intentionally omitted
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
      error: (error, stack) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          AppStrings.failedToLoadCategories + error.toString(),
          style: TextStyle(color: Colors.red[700]),
        ),
      ),
    );
  }

  // Widget _buildCategoryDot(BuildContext context, int index) {
  //   return AnimatedContainer(
  //     duration: const Duration(milliseconds: 300),
  //     margin: const EdgeInsets.symmetric(horizontal: 4),
  //     width: currentCategoryIndex == index ? 24 : 8,
  //     height: 8,
  //     decoration: BoxDecoration(
  //       shape: BoxShape.circle,
  //       color: currentCategoryIndex == index
  //           ? const Color(0xFFB71C1C) // Dark red active
  //           : Colors.grey[400]!,
  //       boxShadow: currentCategoryIndex == index
  //           ? [
  //               BoxShadow(
  //                 color: const Color(0xFFB71C1C).withOpacity(0.4),
  //                 blurRadius: 8,
  //                 spreadRadius: 2,
  //               )
  //             ]
  //           : null,
  //     ),
  //   );
  // }

  void _navigateToCategory(BuildContext context, String categoryId) {
    final query = categoryId;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.navigateToCategorySnackbar + query + AppStrings.categoryLabel)),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FilteredMealsScreen(
          query: query,
          filterType: FilterType.category,
          title: query,
        ),
      ),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback onTap;

  const CategoryItem({
    Key? key,
    required this.category,
    required this.onTap,
    });

    @override
    Widget build(BuildContext context) {
      return GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(
              child: SizedBox(
                width: 60,
                height: 60,
                child: CachedNetworkImage(
                  imageUrl: category.imageUrl,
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
                      Icons.category_outlined,
                      color: Color(0xFF757575),
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 8.0),
              child: Text(
                category.name,
                style: const TextStyle(
                  fontSize: 11,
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
    }
  }
