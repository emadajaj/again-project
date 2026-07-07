import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/models/store_model.dart';

class StoreCard extends StatelessWidget {
  final StoreModel store;
  final VoidCallback? onTap;
  const StoreCard({super.key, required this.store, this.onTap});

  Color get _categoryColor {
    switch (store.category) {
      case 'grocery':
        return const Color(0xFF16a34a);
      case 'bakery':
        return const Color(0xFFd97706);
      case 'butcher':
        return const Color(0xFFdc2626);
      case 'dairy':
        return const Color(0xFF2563eb);
      case 'electronics':
        return const Color(0xFF7c3aed);
      default:
        return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 115,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [AppColors.lightShadow],
        ),
        child: Row(
          children: [
            // Store Avatar
            Container(
              width: 80,
              height: 110,
              decoration: BoxDecoration(
                color: _categoryColor.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: _categoryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        store.initials,
                        style: GoogleFonts.fredoka(
                          fontSize: 26,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Middle Info
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      store.name,
                      style: GoogleFonts.tajawal(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      store.categoryLabel,
                      style: GoogleFonts.tajawal(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on,
                                  size: 10, color: AppColors.white),
                              const SizedBox(width: 3),
                              Text(
                                store.neighborhood,
                                style: GoogleFonts.tajawal(
                                    fontSize: 10, color: AppColors.white),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          store.distanceLabel,
                          style: GoogleFonts.tajawal(
                            fontSize: 12,
                            color: AppColors.lime,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: store.isOpen
                                ? const Color(0xFF16a34a)
                                : AppColors.textGrey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          store.isOpen ? 'مفتوح الآن' : 'مغلق',
                          style: GoogleFonts.tajawal(
                            fontSize: 11,
                            color: store.isOpen
                                ? const Color(0xFF16a34a)
                                : AppColors.textGrey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Right: Earn Rate Badge
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.lime,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${store.ticketsPer1000SYP}',
                        style: GoogleFonts.fredoka(
                            fontSize: 22, color: AppColors.navy),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تذكرة/١٠٠٠',
                    style: GoogleFonts.tajawal(
                      fontSize: 9,
                      color: AppColors.textGrey,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
