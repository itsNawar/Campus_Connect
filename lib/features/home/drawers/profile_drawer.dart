import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/theme/pallete.dart';
import 'package:routemaster/routemaster.dart';

class ProfileDrawer extends ConsumerWidget {
  const ProfileDrawer({super.key});

  void logOut(WidgetRef ref) {
    ref.read(authControllerProvider.notifier).logout();
  }

  void navigateToUserProfile(BuildContext context, String uid) {
    Routemaster.of(context).push('/u/$uid');
  }

  void toggleTheme(WidgetRef ref) {
    ref.read(themeNotifierProvider.notifier).toggleTheme();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider)!;
    final liveUser = ref.watch(getUserDataProvider(user.uid)).value ?? user;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(liveUser.profilePic),
              radius: 70,
            ),
            const SizedBox(height: 10),
            Text(
              liveUser.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                liveUser.role,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
            ListTile(
              title: const Text('My Profile'),
              leading: const Icon(Icons.person),
              onTap: () => navigateToUserProfile(context, liveUser.uid),
            ),
            ListTile(
              title: const Text('Connect Friends'),
              leading: const Icon(Icons.people),
              trailing: liveUser.friendRequests.isNotEmpty
                  ? CircleAvatar(
                      radius: 11,
                      backgroundColor: Pallete.redColor,
                      child: Text(
                        '${liveUser.friendRequests.length}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : null,
              onTap: () => Routemaster.of(context).push('/friends'),
            ),
            ListTile(
              title: const Text('My Campus QR Pass'),
              leading: const Icon(Icons.qr_code),
              onTap: () => Routemaster.of(context).push(
                '/qr-pass/user/${liveUser.uid}?title=${Uri.encodeComponent(liveUser.name)}',
              ),
            ),
            ListTile(
              title: const Text('Scan QR Code'),
              leading: const Icon(Icons.qr_code_scanner),
              onTap: () => Routemaster.of(context).push('/qr-scan'),
            ),
            ListTile(
              title: const Text('Log Out'),
              leading: Icon(
                Icons.logout,
                color: Pallete.redColor,
              ),
              onTap: () => logOut(ref),
            ),
            Switch.adaptive(
              value: ref.watch(themeNotifierProvider.notifier).mode ==
                  ThemeMode.dark,
              onChanged: (val) => toggleTheme(ref),
            ),
          ],
        ),
      ),
    );
  }
}
