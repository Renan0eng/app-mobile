import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/attendances/presentation/attendance_detail_screen.dart';
import '../../features/attendances/presentation/prescriptions_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/doctor/presentation/doctor_attend_screen.dart';
import '../../features/doctor/presentation/doctor_shell.dart';
import '../../features/exams/presentation/send_exams_screen.dart';
import '../../features/forms/presentation/form_response_screen.dart';
import '../../features/patient/presentation/patient_shell.dart';

/// Ponte entre o estado Riverpod e o `refreshListenable` do go_router.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterPage()),
      GoRoute(
        path: '/patient',
        builder: (_, __) => const PatientShell(),
        routes: [
          GoRoute(
            path: 'forms/:id',
            builder: (_, state) =>
                FormResponseScreen(formId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'attendances/:id',
            builder: (_, state) => AttendanceDetailScreen(
              attendanceId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: 'prescriptions',
            builder: (_, __) => const PrescriptionsScreen(),
          ),
          GoRoute(
            path: 'exams',
            builder: (_, state) => SendExamsScreen(
              appointmentId: state.uri.queryParameters['appointmentId'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/doctor',
        builder: (_, __) => const DoctorShell(),
        routes: [
          GoRoute(
            path: 'attend',
            builder: (_, state) => DoctorAttendScreen(
              patientId: state.uri.queryParameters['patientId']!,
              patientName:
                  state.uri.queryParameters['patientName'] ?? 'Paciente',
              appointmentId: state.uri.queryParameters['appointmentId'],
            ),
          ),
          GoRoute(
            path: 'attendances/:id',
            builder: (_, state) => AttendanceDetailScreen(
              attendanceId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      if (auth is AuthLoading) {
        return loc == '/splash' ? null : '/splash';
      }

      final isAuthRoute = loc.startsWith('/auth');
      final isSplash = loc == '/splash';

      if (auth is Unauthenticated) {
        return (isAuthRoute) ? null : '/auth/login';
      }

      // Autenticado: manda para a casa do papel.
      if (auth is Authenticated) {
        final home = auth.user.isDoctor ? '/doctor' : '/patient';
        if (isAuthRoute || isSplash) return home;
        // Evita paciente em rota de médico e vice-versa.
        if (auth.user.isDoctor && loc.startsWith('/patient')) return home;
        if (!auth.user.isDoctor && loc.startsWith('/doctor')) return home;
      }
      return null;
    },
  );
});
