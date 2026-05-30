import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/app_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(profileProvider.notifier).fetchProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(profileProvider);
    final theme = Theme.of(context);
    final avatar = state.profile?.avatar?.trim();

    debugPrint('AVATAR URL: $avatar');
    debugPrint('IS GOOGLE: ${state.profile?.isGoogleAccount}');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ'),
      ),
      body: state.isLoading
          ? const AppLoader(message: 'Đang tải hồ sơ...')
          : state.profile == null
          ? Center(
        child: Text(
          state.errorMessage ?? 'Không có dữ liệu hồ sơ',
          style: theme.textTheme.bodyLarge,
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // CircleAvatar(
                  //   radius: 32,
                  //   child: Text(
                  //     state.profile!.fullName.isNotEmpty
                  //         ? state.profile!.fullName
                  //         .substring(0, 1)
                  //         .toUpperCase()
                  //         : 'U',
                  //   ),
                  // ),
                  ClipOval(
                    child: SizedBox(
                      width: 64,
                      height: 64,
                      child: avatar != null && avatar.isNotEmpty
                          ? CachedNetworkImage(
                        imageUrl: avatar,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) {
                          return CircleAvatar(
                            child: Text(
                              state.profile!.fullName.isNotEmpty
                                  ? state.profile!.fullName.substring(0, 1).toUpperCase()
                                  : 'U',
                            ),
                          );
                        },
                      )
                          : CircleAvatar(
                        child: Text(
                          state.profile!.fullName.isNotEmpty
                              ? state.profile!.fullName.substring(0, 1).toUpperCase()
                              : 'U',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.profile!.fullName,
                          style:
                          theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.profile!.email,
                          style:
                          theme.textTheme.bodyMedium?.copyWith(
                            color: theme
                                .colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.profile!.phone ?? 'Chưa có số điện thoại',
                          style:
                          theme.textTheme.bodyMedium?.copyWith(
                            color: theme
                                .colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Chỉnh sửa hồ sơ'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await context.push('/profile/edit');
                    ref.read(profileProvider.notifier).fetchProfile();
                  },
                ),

                if (!state.profile!.isGoogleAccount) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.lock_outline_rounded),
                    title: const Text('Đổi mật khẩu'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/profile/change-password'),
                  ),
                ],

                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Đăng xuất'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      context.go('/login');
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}