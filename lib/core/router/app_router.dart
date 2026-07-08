import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/agent/agent_dashboard_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/cooperatives/cooperative_dashboard_screen.dart';
import '../../presentation/screens/credits/add_credit_screen.dart';
import '../../presentation/screens/credits/credit_validation_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/exploitation/add_parcelle_screen.dart';
import '../../data/models/parcelle_model.dart';
import '../../data/models/user_model.dart';
import '../../presentation/screens/exploitation/parcelle_detail_screen.dart';
import '../../presentation/screens/analytics/analytics_screen.dart';
import '../../presentation/screens/cooperatives/add_member_screen.dart';
import '../../presentation/screens/map/map_screen.dart';
import '../../presentation/screens/notifications/notifications_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/recolte/recolte_screen.dart';
import '../../presentation/screens/recolte/recolte_history_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/score/score_history_screen.dart';
import '../../presentation/screens/chat/chat_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/score-history',
      builder: (context, state) => const ScoreHistoryScreen(),
    ),
    GoRoute(
      path: '/agent-dashboard',
      builder: (context, state) => const AgentDashboardScreen(),
    ),
    GoRoute(
      path: '/cooperative-dashboard',
      builder: (context, state) => const CooperativeDashboardScreen(),
    ),
    GoRoute(
      path: '/add-parcelle',
      builder: (context, state) {
        final agriculteurId = state.extra is Map
            ? (state.extra as Map)['agriculteurId'] as String?
            : null;
        return AddParcelleScreen(agriculteurId: agriculteurId);
      },
    ),
    GoRoute(
      path: '/parcelle-detail',
      builder: (context, state) {
        if (state.extra is! ParcelleModel) {
          return const Scaffold(
            body: Center(child: Text('Erreur : parcelle introuvable')),
          );
        }
        final parcelle = state.extra as ParcelleModel;
        return ParcelleDetailScreen(parcelle: parcelle);
      },
    ),
    GoRoute(
      path: '/recoltes',
      builder: (context, state) {
        final extra = state.extra is Map
            ? state.extra as Map
            : null;
        return RecolteScreen(
          parcelleId: extra?['parcelleId'] as String?,
        );
      },
    ),
    GoRoute(
      path: '/recolte-history',
      builder: (context, state) => const RecolteHistoryScreen(),
    ),
    GoRoute(
      path: '/add-recolte',
      builder: (context, state) {
        final extra = state.extra is Map
            ? state.extra as Map
            : null;
        return AddRecolteScreen(
          agriculteurId: extra?['agriculteurId'] as String?,
          parcelleId: extra?['parcelleId'] as String?,
        );
      },
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: '/add-credit',
      builder: (context, state) => const AddCreditScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/map',
      builder: (context, state) => const MapScreen(),
    ),
    GoRoute(
      path: '/analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      path: '/add-member',
      builder: (context, state) => const AddMemberScreen(),
    ),
    GoRoute(
      path: '/edit-member',
      builder: (context, state) {
        if (state.extra is! UserModel) {
          return const Scaffold(
            body: Center(child: Text('Erreur : membre introuvable')),
          );
        }
        final member = state.extra as UserModel;
        return AddMemberScreen(existing: member);
      },
    ),
    GoRoute(
      path: '/credit-validation',
      builder: (context, state) => const CreditValidationScreen(),
    ),
    GoRoute(
      path: '/admin-dashboard',
      builder: (context, state) => const CooperativeDashboardScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) {
        final convId = state.extra as String?;
        return ChatScreen(conversationId: convId ?? '');
      },
    ),
  ],
);
