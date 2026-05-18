import 'package:flutter/material.dart';
import 'package:leruze/features/about_us/presentation/pages/settings_page.dart';
import '../themes/app_theme.dart';

class MainAppBar extends StatelessWidget {
  const MainAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.sectionPanel,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppColors.surface, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'Conscious Finance',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: GestureDetector(
              onTap:()=> Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage(),)),
              child: const Icon(Icons.notifications_none_rounded,
                  size: 20, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
