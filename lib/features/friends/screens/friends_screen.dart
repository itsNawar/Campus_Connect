import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campus_connect/core/common/error_text.dart';
import 'package:campus_connect/core/common/loader.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';
import 'package:campus_connect/features/friends/controller/friends_controller.dart';
import 'package:campus_connect/models/user_model.dart';
import 'package:routemaster/routemaster.dart';

class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final currentUid = ref.watch(userProvider)!.uid;

    return ref.watch(getUserDataProvider(currentUid)).when(
          data: (liveCurrentUser) {
            return ref.watch(allCampusUsersProvider).when(
                  data: (allUsers) {
                    final friends = allUsers
                        .where((u) => liveCurrentUser.friends.contains(u.uid))
                        .toList();

                    final incomingRequests = allUsers
                        .where((u) =>
                            liveCurrentUser.friendRequests.contains(u.uid))
                        .toList();

                    final discoverUsers = allUsers.where((u) {
                      final matchesSearch = _searchQuery.isEmpty ||
                          u.name
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ||
                          u.role
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase());
                      return matchesSearch;
                    }).toList();

                    return DefaultTabController(
                      length: 3,
                      child: Scaffold(
                        appBar: AppBar(
                          title: const Text('Connect Friends'),
                          bottom: TabBar(
                            tabs: [
                              Tab(text: 'Friends (${friends.length})'),
                              Tab(
                                text: incomingRequests.isEmpty
                                    ? 'Requests'
                                    : 'Requests (${incomingRequests.length})',
                              ),
                              const Tab(text: 'Discover'),
                            ],
                          ),
                        ),
                        body: TabBarView(
                          children: [
                            // Tab 1: Connected Friends
                            friends.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No connections yet.\nSwitch to Discover to connect with campus peers!',
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: friends.length,
                                    itemBuilder: (context, index) {
                                      final friend = friends[index];
                                      return _buildUserTile(
                                        context: context,
                                        user: friend,
                                        trailing: OutlinedButton(
                                          onPressed: () => ref
                                              .read(friendsControllerProvider
                                                  .notifier)
                                              .removeFriend(
                                                  context, friend.uid),
                                          child: const Text('Connected'),
                                        ),
                                      );
                                    },
                                  ),

                            // Tab 2: Incoming Friend Requests
                            incomingRequests.isEmpty
                                ? const Center(
                                    child: Text('No pending friend requests.'),
                                  )
                                : ListView.builder(
                                    itemCount: incomingRequests.length,
                                    itemBuilder: (context, index) {
                                      final sender = incomingRequests[index];
                                      return _buildUserTile(
                                        context: context,
                                        user: sender,
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ElevatedButton(
                                              onPressed: () => ref
                                                  .read(
                                                      friendsControllerProvider
                                                          .notifier)
                                                  .acceptFriendRequest(
                                                      context, sender.uid),
                                              child: const Text('Accept'),
                                            ),
                                            const SizedBox(width: 6),
                                            IconButton(
                                              icon: const Icon(Icons.close),
                                              tooltip: 'Decline',
                                              onPressed: () => ref
                                                  .read(
                                                      friendsControllerProvider
                                                          .notifier)
                                                  .declineFriendRequest(
                                                      context, sender.uid),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),

                            // Tab 3: Discover & Search Campus Members
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: TextField(
                                    onChanged: (val) =>
                                        setState(() => _searchQuery = val),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Search students, faculty, or staff...',
                                      prefixIcon: const Icon(Icons.search),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: discoverUsers.isEmpty
                                      ? const Center(
                                          child: Text('No matching users.'),
                                        )
                                      : ListView.builder(
                                          itemCount: discoverUsers.length,
                                          itemBuilder: (context, index) {
                                            final person = discoverUsers[index];
                                            final isFriend = liveCurrentUser
                                                .friends
                                                .contains(person.uid);
                                            final hasIncoming = liveCurrentUser
                                                .friendRequests
                                                .contains(person.uid);
                                            final hasSent = person
                                                .friendRequests
                                                .contains(currentUid);

                                            Widget actionWidget;
                                            if (isFriend) {
                                              actionWidget = OutlinedButton(
                                                onPressed: () => Routemaster.of(
                                                        context)
                                                    .push('/u/${person.uid}'),
                                                child: const Text('Friends'),
                                              );
                                            } else if (hasIncoming) {
                                              actionWidget = ElevatedButton(
                                                onPressed: () => ref
                                                    .read(
                                                        friendsControllerProvider
                                                            .notifier)
                                                    .acceptFriendRequest(
                                                        context, person.uid),
                                                child: const Text('Accept'),
                                              );
                                            } else if (hasSent) {
                                              actionWidget = OutlinedButton(
                                                onPressed: () => ref
                                                    .read(
                                                        friendsControllerProvider
                                                            .notifier)
                                                    .cancelFriendRequest(
                                                        context, person.uid),
                                                child: const Text('Requested'),
                                              );
                                            } else {
                                              actionWidget =
                                                  ElevatedButton.icon(
                                                onPressed: () => ref
                                                    .read(
                                                        friendsControllerProvider
                                                            .notifier)
                                                    .sendFriendRequest(
                                                        context, person.uid),
                                                icon: const Icon(
                                                  Icons.person_add,
                                                  size: 16,
                                                ),
                                                label: const Text('Connect'),
                                              );
                                            }

                                            return _buildUserTile(
                                              context: context,
                                              user: person,
                                              trailing: actionWidget,
                                            );
                                          },
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  error: (error, stackTrace) =>
                      Scaffold(body: ErrorText(error: error.toString())),
                  loading: () => const Scaffold(body: Loader()),
                );
          },
          error: (error, stackTrace) =>
              Scaffold(body: ErrorText(error: error.toString())),
          loading: () => const Scaffold(body: Loader()),
        );
  }

  Widget _buildUserTile({
    required BuildContext context,
    required UserModel user,
    required Widget trailing,
  }) {
    return ListTile(
      onTap: () => Routemaster.of(context).push('/u/${user.uid}'),
      leading: CircleAvatar(
        backgroundImage: NetworkImage(user.profilePic),
      ),
      title: Text(
        user.name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${user.role} • ${user.karma} Campus Points'),
      trailing: trailing,
    );
  }
}
