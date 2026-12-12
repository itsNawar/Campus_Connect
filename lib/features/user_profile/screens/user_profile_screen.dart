import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/common/error_text.dart';
import 'package:campus_connect/core/common/loader.dart';
import 'package:campus_connect/core/common/post_card.dart';
import 'package:campus_connect/core/constants/constants.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/features/friends/controller/friends_controller.dart';
import 'package:campus_connect/features/user_profile/controller/user_profile_controller.dart';
import 'package:routemaster/routemaster.dart';

class UserProfileScreen extends ConsumerWidget {
  final String uid;
  const UserProfileScreen({
    super.key,
    required this.uid,
  });

  void navigateToEditUser(BuildContext context) {
    Routemaster.of(context).push('/edit-profile/$uid');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(userProvider)!;
    final isOwnProfile = currentUser.uid == uid;

    return Scaffold(
      body: ref.watch(getUserDataProvider(uid)).when(
            data: (user) => NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverAppBar(
                    expandedHeight: 250,
                    floating: true,
                    snap: true,
                    flexibleSpace: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.network(
                            user.banner.isNotEmpty
                                ? user.banner
                                : Constants.bannerDefault,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: Colors.blueGrey.shade800),
                          ),
                        ),
                        Container(
                          alignment: Alignment.bottomLeft,
                          padding:
                              const EdgeInsets.all(20).copyWith(bottom: 70),
                          child: CircleAvatar(
                            backgroundImage: NetworkImage(
                              user.profilePic.isNotEmpty
                                  ? user.profilePic
                                  : Constants.avatarDefault,
                            ),
                            radius: 45,
                          ),
                        ),
                        Container(
                          alignment: Alignment.bottomLeft,
                          padding: const EdgeInsets.all(20),
                          child: isOwnProfile
                              ? OutlinedButton(
                                  onPressed: () => navigateToEditUser(context),
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 25),
                                  ),
                                  child: const Text('Edit Profile'),
                                )
                              : ref
                                  .watch(getUserDataProvider(currentUser.uid))
                                  .when(
                                    data: (liveMe) {
                                      final isFriend =
                                          liveMe.friends.contains(user.uid);
                                      final hasIncoming = liveMe.friendRequests
                                          .contains(user.uid);
                                      final hasSent = user.friendRequests
                                          .contains(liveMe.uid);

                                      if (isFriend) {
                                        return OutlinedButton.icon(
                                          onPressed: () => ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .removeFriend(context, user.uid),
                                          icon: const Icon(Icons.check),
                                          label: const Text('Connected'),
                                        );
                                      } else if (hasIncoming) {
                                        return ElevatedButton.icon(
                                          onPressed: () => ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .acceptFriendRequest(
                                                  context, user.uid),
                                          icon: const Icon(Icons.person_add),
                                          label: const Text('Accept Request'),
                                        );
                                      } else if (hasSent) {
                                        return OutlinedButton(
                                          onPressed: () => ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .cancelFriendRequest(
                                                  context, user.uid),
                                          child: const Text('Requested'),
                                        );
                                      } else {
                                        return ElevatedButton.icon(
                                          onPressed: () => ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .sendFriendRequest(
                                                  context, user.uid),
                                          icon: const Icon(Icons.person_add),
                                          label: const Text('Connect'),
                                        );
                                      }
                                    },
                                    error: (_, __) => const SizedBox.shrink(),
                                    loading: () => const SizedBox.shrink(),
                                  ),
                        ),
                      ],
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(
                        [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                user.name,
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.blue),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user.role,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              '${user.karma} Campus Points  •  ${user.friends.length} Friends',
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Divider(thickness: 2),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              body: ref.watch(getUserPostsProvider(uid)).when(
                    data: (data) {
                      if (data.isEmpty) {
                        return Center(
                          child: Text(
                            '${user.name} hasn\'t shared any posts yet.',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: data.length,
                        itemBuilder: (BuildContext context, int index) {
                          final post = data[index];
                          return PostCard(post: post);
                        },
                      );
                    },
                    error: (error, stackTrace) {
                      return ErrorText(error: error.toString());
                    },
                    loading: () => const Loader(),
                  ),
            ),
            error: (error, stackTrace) => ErrorText(error: error.toString()),
            loading: () => const Loader(),
          ),
    );
  }
}
