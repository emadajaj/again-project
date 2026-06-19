import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/loading_overlay.dart';
import '../../../../shared/providers/game_provider.dart';
import '../widgets/store_card.dart';

final _selectedCategoryProvider = StateProvider<String>((ref) => 'all');
final _searchQueryProvider = StateProvider<String>((ref) => '');

class StoresScreen extends ConsumerWidget {
  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storesAsync = ref.watch(storesProvider);
    final selectedCategory = ref.watch(_selectedCategoryProvider);
    final searchQuery = ref.watch(_searchQueryProvider);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.navy,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.partnerStores,
              style: GoogleFonts.fredoka(fontSize: 20, color: AppColors.white),
            ),
            Text(
              AppStrings.earnFromPurchase,
              style: GoogleFonts.tajawal(
                fontSize: 12,
                color: AppColors.lime,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                onChanged: (v) =>
                    ref.read(_searchQueryProvider.notifier).state = v,
                style: GoogleFonts.tajawal(fontSize: 14, color: AppColors.navy),
                decoration: InputDecoration(
                  hintText: AppStrings.searchStore,
                  hintStyle: GoogleFonts.tajawal(
                      color: AppColors.textGrey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textGrey),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),
          // Category chips
          Container(
            color: AppColors.navy,
            padding: const EdgeInsets.only(bottom: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: _categories.map((cat) {
                  final selected = selectedCategory == cat.$1;
                  return GestureDetector(
                    onTap: () => ref
                        .read(_selectedCategoryProvider.notifier)
                        .state = cat.$1,
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.lime : AppColors.white,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        cat.$2,
                        style: GoogleFonts.tajawal(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected ? AppColors.navy : AppColors.navy,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Stores list
          Expanded(
            child: storesAsync.when(
              loading: () => const ShimmerList(),
              error: (e, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(AppStrings.errorOccurred,
                        style: GoogleFonts.tajawal(
                            color: AppColors.navy, fontSize: 15)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(storesProvider),
                      child: Text(AppStrings.retryButton),
                    ),
                  ],
                ),
              ),
              data: (stores) {
                final filtered = stores.where((s) {
                  final catMatch = selectedCategory == 'all' ||
                      s.category == selectedCategory;
                  final searchMatch = searchQuery.isEmpty ||
                      s.name.contains(searchQuery) ||
                      s.neighborhood.contains(searchQuery);
                  return catMatch && searchMatch;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🏪', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 12),
                        Text(
                          'لم يتم العثور على متاجر',
                          style: GoogleFonts.tajawal(
                            color: AppColors.navy,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.lime,
                  onRefresh: () async {
                    ref.invalidate(storesProvider);
                    await Future.delayed(const Duration(milliseconds: 600));
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => StoreCard(
                      store: filtered[i],
                      onTap: () =>
                          context.push('/shell/stores/${filtered[i].id}'),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

const _categories = [
  ('all', AppStrings.all),
  ('grocery', AppStrings.grocery),
  ('bakery', AppStrings.bakery),
  ('butcher', AppStrings.butcher),
  ('dairy', AppStrings.dairy),
  ('electronics', AppStrings.electronics),
];
