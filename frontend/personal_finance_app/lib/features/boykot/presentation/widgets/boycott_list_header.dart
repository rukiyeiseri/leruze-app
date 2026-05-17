import 'package:flutter/material.dart';
import '../../../../core/themes/app_theme.dart';

class BoycottListHeader extends StatelessWidget {
  final String title;
  final int total;
  final TextEditingController searchCtrl;
  final ValueChanged<String> onSearch;
  final VoidCallback onBack;

  const BoycottListHeader({
    super.key,
    required this.title,
    required this.total,
    required this.searchCtrl,
    required this.onSearch,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onBack,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.arrow_back_rounded,
                      size: 20, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BOYKOT',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondary,
                        letterSpacing: 1.2),
                  ),
                  Text(title,
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.boycottRedLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$total marka',
                  style: const TextStyle(
                    color: AppColors.boycottRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: searchCtrl,
            onChanged: onSearch,
            decoration: InputDecoration(
              hintText: 'Marka veya kategori ara...',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.hint, size: 20),
              suffixIcon: searchCtrl.text.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        searchCtrl.clear();
                        onSearch('');
                      },
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.hint, size: 18),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
