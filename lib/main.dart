import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_prefs_provider.dart';
import 'features/notices/data/notice_api.dart';
import 'features/notices/data/notice_dio.dart';
import 'features/notices/data/notice_local_store.dart';
import 'features/notices/data/notice_repository_impl.dart';
import 'features/notices/domain/notice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers by itself. We want the
      // error view and a manual Retry instead.
      retry: (retryCount, error) => null,
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        // This is the only place that knows about the data layer.
        noticeRepositoryProvider.overrideWith(
          (ref) => NoticeRepositoryImpl(
            api: NoticeApi(ref.watch(noticeDioProvider)),
            localStore: NoticeLocalStore(ref.watch(sharedPrefsProvider)),
          ),
        ),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        // Language follows the phone's setting.
        saveLocale: false,
        child: const NoticeApp(),
      ),
    ),
  );
}
