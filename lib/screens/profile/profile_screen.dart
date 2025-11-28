import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:split/services/auth_service.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.currentUser;

    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Profile'),
      ),
      child: SafeArea(
        child: user == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      CupertinoIcons.person_circle,
                      size: 100,
                      color: CupertinoColors.systemGrey,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Not Logged In',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    CupertinoButton.filled(
                      child: const Text('Login'),
                      onPressed: () => context.push('/login'),
                    ),
                  ],
                ),
              )
            : ListView(
                children: [
                  const SizedBox(height: 32),
                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          CupertinoIcons.person_crop_circle_fill,
                          size: 100,
                          color: CupertinoColors.systemIndigo,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.displayName ?? 'User',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.email ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  CupertinoListSection.insetGrouped(
                    children: [
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.settings),
                        title: const Text('Settings'),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () {
                          // TODO: Navigate to settings
                        },
                      ),
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.info_circle),
                        title: const Text('About'),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () {
                          // TODO: Show about
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CupertinoButton(
                      color: CupertinoColors.destructiveRed,
                      child: const Text('Logout'),
                      onPressed: () async {
                        final confirmed = await showCupertinoDialog<bool>(
                          context: context,
                          builder: (context) => CupertinoAlertDialog(
                            title: const Text('Logout'),
                            content: const Text('Are you sure you want to logout?'),
                            actions: [
                              CupertinoDialogAction(
                                child: const Text('Cancel'),
                                onPressed: () => Navigator.pop(context, false),
                              ),
                              CupertinoDialogAction(
                                isDestructiveAction: true,
                                child: const Text('Logout'),
                                onPressed: () => Navigator.pop(context, true),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true && context.mounted) {
                          await context.read<AuthService>().signOut();
                          if (context.mounted) {
                            context.go('/login');
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
