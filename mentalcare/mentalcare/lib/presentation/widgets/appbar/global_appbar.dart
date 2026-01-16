import 'package:flutter/material.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';

class GlobalAppBar extends StatelessWidget implements PreferredSizeWidget {
  // 1. Add the boolean variable
  final bool showBackButton;

  const GlobalAppBar({
    super.key,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        padding: const EdgeInsets.fromLTRB(10, 8, 20, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 2. Wrap title in a Row to accommodate the back button
            Row(
              children: [
                if (showBackButton)
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 20),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                Text('Mental Health Care', style: AppTextStyles.title),
              ],
            ),
            const Icon(
              Icons.notifications,
              color: AppColor.buttonSecondary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}