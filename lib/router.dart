import 'package:campus_connect/features/auth/screens/login_screen.dart';
import 'package:campus_connect/features/community/screens/add_mods_screen.dart';
import 'package:campus_connect/features/community/screens/community_screen.dart';
import 'package:campus_connect/features/community/screens/create_community_screen.dart';
import 'package:campus_connect/features/community/screens/edit_community_screen.dart';
import 'package:campus_connect/features/community/screens/mod_tools_screen.dart';
import 'package:campus_connect/features/friends/screens/friends_screen.dart';
import 'package:campus_connect/features/home/screens/home_screen.dart';
import 'package:campus_connect/features/notifications/screens/notifications_screen.dart';
import 'package:campus_connect/features/post/screens/add_post_screen.dart';
import 'package:campus_connect/features/post/screens/add_post_type_screen.dart';
import 'package:campus_connect/features/post/screens/comments_screen.dart';
import 'package:campus_connect/features/qr/screens/qr_generator_screen.dart';
import 'package:campus_connect/features/qr/screens/qr_scanner_screen.dart';
import 'package:campus_connect/features/user_profile/screens/edit_profile_screen.dart';
import 'package:campus_connect/features/user_profile/screens/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:routemaster/routemaster.dart';

final loggedOutRoute = RouteMap(
  routes: {
    '/': (_) => const MaterialPage(child: LoginScreen()),
  },
);

final loggedInRoute = RouteMap(
  routes: {
    '/': (_) => const MaterialPage(child: HomeScreen()),
    '/notifications': (_) => const MaterialPage(child: NotificationsScreen()),
    '/friends': (_) => const MaterialPage(child: FriendsScreen()),
    '/qr-scan': (_) => const MaterialPage(child: QrScannerScreen()),
    '/qr-pass/:type/:id': (routeData) => MaterialPage(
          child: QrGeneratorScreen(
            type: routeData.pathParameters['type']!,
            targetId: routeData.pathParameters['id']!,
            displayTitle: routeData.queryParameters['title'] ??
                routeData.pathParameters['id']!,
          ),
        ),
    '/create-community': (_) =>
        const MaterialPage(child: CreateCommunityScreen()),
    '/r/:name': (route) => MaterialPage(
          child: CommunityScreen(
            name: route.pathParameters['name']!,
          ),
        ),
    '/mod-tools/:name': (routeData) => MaterialPage(
          child: ModToolsScreen(
            name: routeData.pathParameters['name']!,
          ),
        ),
    '/edit-community/:name': (routeData) => MaterialPage(
          child: EditCommunityScreen(
            name: routeData.pathParameters['name']!,
          ),
        ),
    '/add-mods/:name': (routeData) => MaterialPage(
          child: AddModsScreen(
            name: routeData.pathParameters['name']!,
          ),
        ),
    '/u/:uid': (routeData) => MaterialPage(
          child: UserProfileScreen(
            uid: routeData.pathParameters['uid']!,
          ),
        ),
    '/edit-profile/:uid': (routeData) => MaterialPage(
          child: EditProfileScreen(
            uid: routeData.pathParameters['uid']!,
          ),
        ),
    '/add-post': (_) => const MaterialPage(child: AddPostScreen()),
    '/add-post/:type': (routeData) => MaterialPage(
          child: AddPostTypeScreen(
            type: routeData.pathParameters['type']!,
          ),
        ),
    '/post/:postId/comments': (route) => MaterialPage(
          child: CommentsScreen(
            postId: route.pathParameters['postId']!,
          ),
        ),
    '/:name': (route) => MaterialPage(
          child: CommunityScreen(
            name: route.pathParameters['name']!,
          ),
        ),
  },
);
