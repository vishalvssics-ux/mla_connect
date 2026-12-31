import 'package:flutter/material.dart';
import 'package:mla_connect_/notification/notification_page.dart';
import 'package:mla_connect_/providers/dashboard_provider.dart';
import 'package:provider/provider.dart';

class AppDashboardColors {
  AppDashboardColors._();

  static const Color primaryBlue = Color(0xFF0A4DA2);
  static const Color deepNavy = Color(0xFF064E78);
  static const Color accentGreen = Color(0xFF15803D);
  static const Color pageBg = Color(0xFFF6F8FC);
  static const Color cardBg = Colors.white;
  static const Color borderColor = Color(0xFFE4E8EF);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
}

class DashboardTopBar extends StatelessWidget {
  const DashboardTopBar({
    super.key,
    this.showBack = false,
    this.subtitle,
    this.trailing,
    this.showNotificationBell = false,
  });

  final bool showBack;
  final String? subtitle;
  final Widget? trailing;
  final bool showNotificationBell;

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.watch<DashboardProvider>().unreadNotifications;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (showBack) ...[
            InkWell(
              onTap: () => Navigator.maybePop(context),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6FA),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppDashboardColors.borderColor),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppDashboardColors.textPrimary,
                  size: 19,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ] else ...[
            Container(
              width: 38,
              height: 38,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFD4E4F7)),
              ),
              child: Image.asset(
                'assets/images/mla_connect_logo.png',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                    children: [
                      TextSpan(
                        text: 'MLA ',
                        style: TextStyle(color: AppDashboardColors.primaryBlue),
                      ),
                      TextSpan(
                        text: 'Connect',
                        style: TextStyle(color: AppDashboardColors.accentGreen),
                      ),
                    ],
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppDashboardColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (showNotificationBell) ...[
            if (trailing != null) const SizedBox(width: 8),
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              ),
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F6FA),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppDashboardColors.borderColor),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppDashboardColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEF4444),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DashboardBannerCard extends StatelessWidget {
  const DashboardBannerCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.icon,
  });

  final String title;
  final String subtitle;
  final String? badgeText;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0F6FF),
            Color(0xFFDCEBFF),
          ],
        ),
        border: Border.all(color: const Color(0xFFD4E4F7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: AppDashboardColors.primaryBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (badgeText != null && badgeText!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText!,
                      style: const TextStyle(
                        color: AppDashboardColors.primaryBlue,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  title,
                  style: const TextStyle(
                    color: AppDashboardColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF4B5563),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
