import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/injection_container.dart' as di;
import 'core/network/dio_client.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/manager/auth_cubit.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await di.init();

  try {
    await Firebase.initializeApp();
    final pushService = di.sl<PushNotificationService>();
    await pushService.init();
    debugPrint('Firebase Initialized Successfully');

    final jwtToken = await DioClient.getToken();
    if (jwtToken != null && jwtToken.isNotEmpty) {
      final fcmToken = await pushService.getFcmToken();
      if (fcmToken != null) {
        final authRepo = di.sl<AuthRepository>();
        await authRepo.updateFcmToken(fcmToken);
        debugPrint('FCM Token Synced on Startup: $fcmToken');
      }
    }
  } catch (e) {
    debugPrint('Firebase Initialization Error: $e');
  }

  runApp(const KingdomUniversityApp());
}

class KingdomUniversityApp extends StatelessWidget {
  const KingdomUniversityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.sl<AuthCubit>()),
        BlocProvider(create: (_) => di.sl<ThemeCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'جامعة المملكة',
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar', 'AE')],
            locale: const Locale('ar', 'AE'),
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
