import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:byd_properties/features/auth/presentation/login_screen.dart';
import 'package:byd_properties/features/home/presentation/app_shell.dart';
import 'package:byd_properties/features/admin/presentation/admin_dashboard.dart';
import 'package:byd_properties/features/agent/presentation/agent_dashboard.dart';
import 'package:byd_properties/features/auth/providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      // Still loading — don't redirect, stay on initial route
      if (authState.isLoading) return null;

      final isAuthenticated = authState.value?.session != null;
      final isGoingToLogin = state.matchedLocation == '/login';

      if (!isAuthenticated && !isGoingToLogin) {
        return '/login';
      }
      
      if (isAuthenticated && isGoingToLogin) {
        // Here you would check user role in production to route to admin or agent
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const AppShell(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/agent',
        builder: (context, state) => const AgentDashboard(),
      ),
    ],
  );
});
