import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mentalcare/presentation/screens/settings/controller/settings_controller.dart';

class Settings extends StatelessWidget {
  Settings({super.key});
  final SettingsController controller = Get.put(SettingsController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final user = controller.userData;
                final emailDisplay = user['email'] ?? 'Loading...';
                return _buildProfileHeader(email: emailDisplay);
              }),
              SizedBox(height: 24.h),
              // --- NEW EMERGENCY SECTION ---
              _buildSectionTitle("Emergency Support"),
              _buildGroupedSection([
                _buildListTile(
                  Icons.local_hospital_outlined,
                  "Hospital Hotline",
                  showArrow: true,
                  // Logic to call or show numbers
                  onTap: () => _showModal(
                    title: "Hospital Hotline",
                    content: "Emergency: 911\nLocal Hospital: +1 (555) 000-0000\n\nWould you like to call now?",
                  ),
                ),
              ]),
              SizedBox(height: 24.h),

              _buildSectionTitle("Account"),
              _buildGroupedSection([
                _buildDivider(),
                Obx(() => _buildListTile(
                      Icons.notifications_none_rounded,
                      "Notifications",
                      isSwitch: true,
                      switchValue: controller.notificationsEnabled.value,
                      onSwitchChanged: controller.toggleNotifications,
                    )),
                _buildDivider(),
                _buildListTile(
                  Icons.shield_outlined,
                  "Privacy & Security",
                  showArrow: true,
                  onTap: () => _showModal(
                    title: "Privacy & Security",
                    content:
                        "Here you can manage your privacy settings, password, and security options.",
                  ),
                ),
              ]),

              SizedBox(height: 24.h),
              _buildSectionTitle("Preferences"),
              _buildGroupedSection([
              
          
                Obx(() => _buildListTile(
                      Icons.notifications_none_rounded,
                      "Daily Check-in Reminder",
                      isSwitch: true,
                      switchValue: controller.dailyReminderEnabled.value,
                      onSwitchChanged: controller.toggleDailyReminder,
                    )),
              ]),

              SizedBox(height: 24.h),
              _buildSectionTitle("Support"),
              _buildGroupedSection([
                _buildListTile(
                  Icons.help_outline,
                  "Help & Support",
                  showArrow: true,
                  onTap: () => _showModal(
                    title: "Help & Support",
                    content:
                        "Need help? Contact our support team or check the FAQ section.",
                  ),
                ),
                _buildDivider(),
                _buildListTile(
                  Icons.favorite_border,
                  "About MindCare",
                  showArrow: true,
                  onTap: () => _showModal(
                    title: "About MindCare",
                    content: "MindCare v1.0.0\nYour mental health companion.",
                  ),
                ),
              ]),

              SizedBox(height: 30.h),
              _buildLogoutButton(),
              SizedBox(height: 20.h),
              Center(
                child: Text(
                  "MindCare v1.0.0",
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Helpers ---
  Widget _buildProfileHeader({required String email}) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          Container(
            height: 60.w,
            width: 60.w,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFF8E9EFA), Color(0xFF63D8D6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              Icons.person,
              color: Colors.white54,
              size: 40.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Text(
              email,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3142),
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.grey[400],
            size: 16.sp,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF5C6178),
        ),
      ),
    );
  }

  Widget _buildGroupedSection(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildListTile(
    IconData icon,
    String title, {
    bool showArrow = false,
    bool isSwitch = false,
    bool switchValue = false,
    VoidCallback? onTap,
    Function(bool)? onSwitchChanged,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F4FF),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF9181F4), size: 22.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFF2D3142),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (isSwitch)
              Transform.scale(
                scale: 0.8,
                child: CupertinoSwitch(
                  activeColor: const Color(0xFF9181F4),
                  value: switchValue,
                  onChanged: onSwitchChanged,
                ),
              ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.grey[400],
                size: 16.sp,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, color: Colors.grey[100], indent: 55.w);
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => controller.logout(),
        icon: const Icon(Icons.logout, color: Color(0xFFE74C3C)),
        label: Text(
          "Log Out",
          style: TextStyle(
            color: const Color(0xFFE74C3C),
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFFFE5E5)),
          padding: EdgeInsets.symmetric(vertical: 14.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          backgroundColor: Colors.white,
        ),
      ),
    );
  }

  void _showModal({required String title, required String content}) {
    Get.defaultDialog(
      title: title,
      middleText: content,
      textConfirm: "OK",
      onConfirm: () => Get.back(),
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFF9181F4),
      radius: 20.r,
    );
  }
}
