import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mentalcare/config/app_color.dart';
import 'package:mentalcare/config/app_text.dart';

class BranchFilter extends StatelessWidget {
  final List<String> branches;
  final String selectedBranch;
  final ValueChanged<String> onSelect;

  const BranchFilter({
    super.key,
    required this.branches,
    required this.selectedBranch,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Select Branch",
                  style: AppTextStyles.subtitle.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.close, size: 25),
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Branch list
            ...branches.map((branch) {
              final isSelected = branch == selectedBranch;
              return GestureDetector(
                onTap: () {
                  onSelect(branch);
                  Navigator.of(context).pop();
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 10.h),
                  padding:
                      EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColor.primaryLight.withOpacity(0.15)
                        : AppColor.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color:
                          isSelected ? AppColor.primary : AppColor.border,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        branch,
                        style: AppTextStyles.body.copyWith(
                          color: isSelected
                              ? AppColor.primary
                              : AppColor.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle,
                            color: AppColor.primary, size: 22.w),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
