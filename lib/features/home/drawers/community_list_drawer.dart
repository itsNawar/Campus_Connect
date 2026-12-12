import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/common/error_text.dart';
import 'package:campus_connect/core/common/loader.dart';
import 'package:campus_connect/core/common/sign_in_button.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/features/community/controller/community_controller.dart';
import 'package:campus_connect/models/community_model.dart';
import 'package:routemaster/routemaster.dart';

class CommunityListDrawer extends ConsumerWidget {
  const CommunityListDrawer({super.key});

  void navigateToCreateCommunity(BuildContext context) {
    Routemaster.of(context).push('/create-community');
  }

  void navigateToCommunity(BuildContext context, Community community) {
    Navigator.of(context).pop();
    Routemaster.of(context).push('/${community.name}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider)!;
    final isGuest = !user.isAuthenticated;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            isGuest
                ? const SignInButton()
                : ListTile(
                    title: const Text('Create a community'),
                    leading: const Icon(Icons.add),
                    onTap: () => navigateToCreateCommunity(context),
                  ),
            const Divider(),
            Expanded(
              child: ref.watch(allCommunitiesProvider).when(
                    data: (allCommunities) {
                      if (allCommunities.isEmpty) {
                        return const Center(
                          child: Text('No communities created yet.'),
                        );
                      }

                      final joinedCommunities = allCommunities
                          .where((c) => c.members.contains(user.uid))
                          .toList();
                      final otherCommunities = allCommunities
                          .where((c) => !c.members.contains(user.uid))
                          .toList();

                      return ListView(
                        children: [
                          if (!isGuest && joinedCommunities.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                              child: Text(
                                'MY COMMUNITIES',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            ...joinedCommunities.map(
                              (community) => ListTile(
                                leading: CircleAvatar(
                                  backgroundImage:
                                      NetworkImage(community.avatar),
                                ),
                                title: Text(community.name),
                                subtitle: Text(
                                  '${community.members.length} ${community.members.length == 1 ? 'member' : 'members'}',
                                ),
                                onTap: () =>
                                    navigateToCommunity(context, community),
                              ),
                            ),
                            const Divider(),
                          ],
                          const Padding(
                            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                            child: Text(
                              'ALL CAMPUS COMMUNITIES',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          ...(isGuest ? allCommunities : otherCommunities).map(
                            (community) => ListTile(
                              leading: CircleAvatar(
                                backgroundImage: NetworkImage(community.avatar),
                              ),
                              title: Text(community.name),
                              subtitle: Text(
                                '${community.members.length} ${community.members.length == 1 ? 'member' : 'members'}',
                              ),
                              trailing: isGuest
                                  ? null
                                  : OutlinedButton(
                                      onPressed: () => ref
                                          .read(communityControllerProvider
                                              .notifier)
                                          .joinCommunity(community, context),
                                      child: const Text('Join'),
                                    ),
                              onTap: () =>
                                  navigateToCommunity(context, community),
                            ),
                          ),
                          if (!isGuest && otherCommunities.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'You have joined all available campus communities!',
                                style:
                                    TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ),
                        ],
                      );
                    },
                    error: (error, stackTrace) => ErrorText(
                      error: error.toString(),
                    ),
                    loading: () => const Loader(),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
