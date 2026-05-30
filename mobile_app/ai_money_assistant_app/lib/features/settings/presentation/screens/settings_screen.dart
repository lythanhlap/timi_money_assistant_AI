import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../providers/app_settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // const SettingsScreen({super.key});
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(profileProvider.notifier).fetchProfile();
    });
  }

  String _themeLabel(ThemeMode mode, String lang) {
    if (lang == 'en') {
      switch (mode) {
        case ThemeMode.system:
          return 'System';
        case ThemeMode.light:
          return 'Light';
        case ThemeMode.dark:
          return 'Dark';
      }
    }

    switch (mode) {
      case ThemeMode.system:
        return 'Theo hệ thống';
      case ThemeMode.light:
        return 'Sáng';
      case ThemeMode.dark:
        return 'Tối';
    }
  }

  String _languageLabel(String code) {
    return code == 'en' ? 'English' : 'Tiếng Việt';
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final settings = ref.watch(appSettingsProvider);
    final settingsNotifier = ref.read(appSettingsProvider.notifier);
    final user = authState.user;
    final profileState = ref.watch(profileProvider);
    final profile = profileState.profile;
    final avatar = profile?.avatar?.trim();

    final lang = settings.languageCode;
    final isEnglish = lang == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEnglish ? 'Settings' : 'Cài đặt'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundImage: avatar != null && avatar.isNotEmpty
                    ? NetworkImage(avatar)
                    : null,
                child: avatar == null || avatar.isEmpty
                    ? Text(
                  ((profile?.fullName ?? user?.fullName ?? '').isNotEmpty)
                      ? (profile?.fullName ?? user!.fullName)
                      .substring(0, 1)
                      .toUpperCase()
                      : 'U',
                )
                    : null,
              ),
              title: Text(
                user?.fullName ?? (isEnglish ? 'User' : 'Người dùng'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(user?.email ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile'),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(isEnglish ? 'Profile' : 'Hồ sơ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/profile'),
                ),
                if (!(profile?.isGoogleAccount ?? false)) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: Text(
                      isEnglish ? 'Change password' : 'Đổi mật khẩu',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile/change-password'),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(isEnglish ? 'Categories' : 'Danh mục'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/categories'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.palette_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEnglish ? 'Theme' : 'Giao diện',
                          style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DropdownButton<ThemeMode>(
                        value: settings.themeMode,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem(
                            value: ThemeMode.system,
                            child: Text(_themeLabel(ThemeMode.system, lang)),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.light,
                            child: Text(_themeLabel(ThemeMode.light, lang)),
                          ),
                          DropdownMenuItem(
                            value: ThemeMode.dark,
                            child: Text(_themeLabel(ThemeMode.dark, lang)),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          settingsNotifier.setThemeMode(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.notifications_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEnglish ? 'Notifications' : 'Thông báo',
                          style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Switch(
                        value: settings.notificationsEnabled,
                        onChanged: (value) {
                          settingsNotifier.setNotificationsEnabled(value);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.language_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEnglish ? 'Language' : 'Ngôn ngữ',
                          style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DropdownButton<String>(
                        value: settings.languageCode,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem(
                            value: 'vi',
                            child: Text(_languageLabel('vi')),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(_languageLabel('en')),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          settingsNotifier.setLanguageCode(value);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: Text(isEnglish ? 'Logout' : 'Đăng xuất'),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go('/login');
                }
              },
              // onTap: () async {
              //   final fcmToken = await FirebaseMessaging.instance.getToken();
              //
              //   if (fcmToken != null) {
              //     await ref
              //         .read(deviceTokenRepositoryProvider)
              //         .logoutCurrentDevice(fcmToken);
              //   }
              //
              //   await ref.read(authProvider.notifier).logout();
              //
              //   if (context.mounted) {
              //     context.go('/login');
              //   }
              // },
            ),
          ),
        ],
      ),
    );
  }
}