import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme_controller.dart';
import '../../location/data/location_controller.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../../notifications/data/notification_repository.dart';
import '../../notifications/domain/app_notification.dart';
import '../../notifications/presentation/notification_center_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import 'global_search_screen.dart';
import 'home_dashboard.dart';
import '../../settings/presentation/account_settings_screen.dart';

part 'overview_screen_parts.dart';

const Color _green = Color(0xFF0E9F57);
const Color _greenLight = Color(0xFF47E582);
const Color _gold = Color(0xFFE9B72B);

const Color _darkBackground = Color(0xFF03100C);
const Color _darkCard = Color(0xFF071B14);
const Color _darkCardSoft = Color(0xFF0B261B);

const Color _lightBackground = Color(0xFFF4F8F5);

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({
    super.key,
    required this.themeController,
    this.onOpenTeams,
    this.onOpenTournaments,
  });

  final ThemeController themeController;

  /// Cambian de pestaña en la barra inferior.
  final VoidCallback? onOpenTeams;
  final VoidCallback? onOpenTournaments;

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return _HomeContent(
        user: null,
        themeController: themeController,
        onOpenTeams: onOpenTeams,
        onOpenTournaments: onOpenTournaments,
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        return _HomeContent(
          user: snapshot.data,
          themeController: themeController,
          onOpenTeams: onOpenTeams,
          onOpenTournaments: onOpenTournaments,
        );
      },
    );
  }
}
