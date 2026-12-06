import 'dart:async';
import 'dart:developer';

import 'package:drift_sync_flutter/drift_sync_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart'
    show Firebase, FirebaseOptions;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trakli/core/app_update/app_version_info.dart';
import 'package:trakli/core/app_update/feature_remote_config.dart';
import 'package:trakli/core/app_update/remote_update_check.dart';
import 'package:trakli/core/error/crash_reporting.dart';
import 'package:trakli/core/error/crash_reporting/user_context_service.dart';
import 'package:trakli/core/error/error_handler.dart';
import 'package:trakli/core/purchases/revenue_cat_bootstrap.dart';
import 'package:trakli/core/sync/sync_database.dart';
import 'package:trakli/data/services/budget/budget_progress_recomputer.dart';
import 'package:trakli/di/injection.dart';
import 'package:trakli/presentation/utils/globals.dart';

/// Adds a global error handler to the Flutter app.
///
/// The error handler logs the error and its stack trace to the console.
///
/// The error handler also initializes the Flutter app by calling [WidgetsFlutterBinding.ensureInitialized] and running the app in a zone guarded against errors.
///
/// [environment] is the injectable environment for DI and crash reporting.
/// Pass [Environment.dev] for development and staging; [Environment.prod] for production.
Future<void> bootstrap(
  FutureOr<Widget> Function() builder, {
  required String environment,
  bool sendCrashlyticsZoneErrors = true,
  FirebaseOptions? firebaseOptions,
}) async {
  // Initialize crash reporting service outside the zone to make it available in error handler
  CrashReportingService? crashReportingService;

  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Force Portrait Mode
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      // Initialize Firebase
      await Firebase.initializeApp(
        options: firebaseOptions,
      );

      // RevenueCat can stall on bad networks; don't hold the native splash forever.
      try {
        await configureRevenueCat().timeout(const Duration(seconds: 10));
      } catch (e, st) {
        log('configureRevenueCat failed/timed out: $e', stackTrace: st);
      }

      configureDependencies(environment);

      // Initialize crash reporting
      crashReportingService = getIt<CrashReportingService>();
      await crashReportingService?.initialize();
      await crashReportingService?.setCustomKey('environment', environment);

      // Initialize independent services in parallel (each has its own timeout).
      await Future.wait([
        getIt<UserContextService>().initialize(),
        getIt<AppVersionInfo>().initialize(),
        getIt<RemoteUpdateCheck>().initialize(),
        FeatureRemoteConfig.initialize(),
      ]).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          log('bootstrap: service init timed out; continuing to runApp');
          return <void>[];
        },
      );

      // Wire sync triggers: lifecycle, connectivity, periodic timer.
      final synchronizer = getIt<SynchAppDatabase>();
      final triggers = SyncTriggers(
        onTrigger: (_) => synchronizer.sync(),
        onPause: (_) => synchronizer.cancel(),
        interval: const Duration(minutes: 5),
      );
      await triggers.attach();
      getIt.registerSingleton<SyncTriggers>(triggers);

      getIt<BudgetProgressRecomputer>().attachFxSelfHeal();

      // Set up error handler with crash reporting
      ErrorHandler.setCrashReportingService(crashReportingService!);

      // Set up BlocObserver for crash reporting
      Bloc.observer = AppBlocObserver(crashReportingService);

      await EasyLocalization.ensureInitialized();

      runApp(
        EasyLocalization(
          supportedLocales: supportedLanguages,
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            ensureScreenSize: true,
            child: await builder(),
          ),
        ),
      );
    },
    (error, stackTrace) {
      log(error.toString(), stackTrace: stackTrace);
      // Prefer the instance captured after DI init — looking up GetIt here
      // can itself throw if configureDependencies never finished.
      crashReportingService?.recordFatalError(
        error,
        stackTrace: stackTrace,
        reason: 'Unhandled Error',
      );
    },
  );
}
