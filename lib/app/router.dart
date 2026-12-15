import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/auth/auth_provider.dart';
import '../core/network/dio_client.dart';
import '../features/students/presentation/screens/student_list_screen.dart';
import '../features/students/presentation/screens/student_form_screen.dart';
import '../features/students/presentation/screens/student_detail_screen.dart';
import '../features/students/presentation/providers/student_provider.dart';
import '../main.dart' show navigatorKey;
import '../screens/chatbot_screen.dart';
import '../screens/grades_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.read(authControllerProvider);
  DioClient().onUnauthorized = auth.setUnauthenticated;

  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final isPublic = loc == '/splash' || loc == '/login' || loc == '/register';

      if (!auth.isInitialized) {
        return loc == '/splash' ? null : '/splash';
      }

      if (!auth.isAuthenticated) {
        return (loc == '/login' || loc == '/register') ? null : '/login';
      }

      if (isPublic) {
        return '/home';
      }

      if (loc.startsWith('/students') && !auth.isStaff) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: '/grades',
        builder: (_, __) => const GradesScreen(),
      ),
      GoRoute(
        path: '/chatbot',
        builder: (_, __) => const ChatbotScreen(),
      ),
      GoRoute(
        path: '/students',
        builder: (_, __) => const StudentListScreen(),
        routes: [
          GoRoute(
            path: 'create',
            builder: (_, __) => const StudentFormScreen(),
          ),
          GoRoute(
            path: ':id',
            builder: (ctx, state) {
              final id = int.parse(state.pathParameters['id']!);
              return StudentDetailScreen(studentId: id);
            },
            routes: [
              GoRoute(
                path: 'edit',
                builder: (ctx, state) {
                  final id = int.parse(state.pathParameters['id']!);
                  final students = ProviderScope.containerOf(ctx)
                      .read(studentListProvider)
                      .students;
                  final student = students.where((s) => s.id == id).firstOrNull;
                  return StudentFormScreen(student: student, studentId: id);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});


