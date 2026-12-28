import 'package:attendance_mobile/core/network/dio_client.dart';
import 'package:attendance_mobile/core/providers/locale_provider.dart';
import 'package:attendance_mobile/core/security/device_info_service.dart';
import 'package:attendance_mobile/core/services/app_update_service.dart';
import 'package:attendance_mobile/core/storage/secure_storage_service.dart';
import 'package:attendance_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:attendance_mobile/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnauthenticatedAuthNotifier extends AuthNotifier {
  @override
  Future<AuthState> build() async {
    return const AuthState(deviceId: 'TEST-DEVICE-001');
  }
}

class _SeenOnboardingNotifier extends OnboardingSeenNotifier {
  @override
  Future<bool> build() async => true;
}

class _TestLocaleNotifier extends LocaleNotifier {
  _TestLocaleNotifier(this.initialLang);

  final AppLanguage initialLang;

  @override
  AppLanguage build() => initialLang;

  @override
  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
  }
}

class _NoOpAppUpdateService extends AppUpdateService {
  _NoOpAppUpdateService()
      : super(
          DioClient(
            storageService: SecureStorageService(),
            deviceInfoService: DeviceInfoService(
              storageService: SecureStorageService(),
            ),
          ),
        );

  @override
  Future<AppUpdateInfo?> checkForUpdate() async => null;
}

void main() {
  testWidgets('Renders GeoPlus LoginScreen when unauthenticated', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UnauthenticatedAuthNotifier.new),
          onboardingSeenProvider.overrideWith(_SeenOnboardingNotifier.new),
          localeProvider.overrideWith(() => _TestLocaleNotifier(AppLanguage.en)),
          appUpdateServiceProvider.overrideWithValue(_NoOpAppUpdateService()),
        ],
        child: const GeoPlusApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GeoPlus'), findsOneWidget);
    expect(find.text('by NexaDev Myanmar'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Hardware Device ID: TEST-DEVICE-001'), findsOneWidget);
  });

  testWidgets('Switches LoginScreen copy to Burmese when locale is my', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(_UnauthenticatedAuthNotifier.new),
          onboardingSeenProvider.overrideWith(_SeenOnboardingNotifier.new),
          localeProvider.overrideWith(() => _TestLocaleNotifier(AppLanguage.my)),
          appUpdateServiceProvider.overrideWithValue(_NoOpAppUpdateService()),
        ],
        child: const GeoPlusApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('အကောင့်ဝင်ရောက်မည်'), findsOneWidget);
    expect(find.text('စကားဝှက် မေ့နေပါသလား?'), findsOneWidget);
  });

  test('AppUpdateService.compareVersions compares semver strings accurately', () {
    expect(AppUpdateService.compareVersions('1.0.2', '1.0.3'), lessThan(0));
    expect(AppUpdateService.compareVersions('1.0.2+3', '1.0.2'), equals(0));
    expect(AppUpdateService.compareVersions('1.1.0', '1.0.9'), greaterThan(0));
  });
}
