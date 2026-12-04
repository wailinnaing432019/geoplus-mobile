import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attendance_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:attendance_mobile/main.dart';

class _UnauthenticatedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState(deviceId: 'TEST-DEVICE-001');
  }
}

void main() {
  testWidgets('Renders GeoPlus LoginScreen when unauthenticated', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UnauthenticatedAuthNotifier.new),
        ],
        child: const GeoPlusApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GeoPlus'), findsOneWidget);
    expect(find.text('by NexaDev Myanmar'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Hardware Device ID: TEST-DEVICE-001'), findsOneWidget);
  });
}
