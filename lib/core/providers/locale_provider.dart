import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core_providers.dart';

enum AppLanguage { en, my }

class LocaleNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    _loadSavedLocale();
    return AppLanguage.en;
  }

  Future<void> _loadSavedLocale() async {
    final saved = await ref.read(secureStorageServiceProvider).getLocale();
    if (saved == 'my') {
      state = AppLanguage.my;
    } else if (saved == 'en') {
      state = AppLanguage.en;
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    state = lang;
    await ref
        .read(secureStorageServiceProvider)
        .saveLocale(lang == AppLanguage.my ? 'my' : 'en');
  }

  Future<void> toggle() async {
    final next = state == AppLanguage.en ? AppLanguage.my : AppLanguage.en;
    await setLanguage(next);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, AppLanguage>(
  LocaleNotifier.new,
);

class OnboardingSeenNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return ref.read(secureStorageServiceProvider).hasSeenOnboarding();
  }

  Future<void> markSeen() async {
    await ref.read(secureStorageServiceProvider).setOnboardingSeen(true);
    state = const AsyncData(true);
  }
}

final onboardingSeenProvider = AsyncNotifierProvider<OnboardingSeenNotifier, bool>(
  OnboardingSeenNotifier.new,
);
