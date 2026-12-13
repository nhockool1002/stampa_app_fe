import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/api/api_client.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme.dart';
import 'data/providers.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi');
  runApp(const ProviderScope(retry: stampaRetry, child: StampaApp()));
}

class StampaApp extends ConsumerWidget {
  const StampaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
        title: 'Stampa',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ref.watch(themeModeProvider),
        routerConfig: router,
        locale: const Locale('vi'),
        supportedLocales: const [Locale('vi'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      );
}

/// Chính sách tự thử lại của Riverpod: lỗi đăng nhập / lỗi nghiệp vụ 4xx hiện ngay (không thử lại),
/// lỗi mạng / máy chủ thử lại tối đa 3 lần (0,5 s → 1 s → 2 s).
Duration? stampaRetry(int retryCount, Object error) {
  if (error is ApiException && (error.isAuth || error.isPermanent)) return null;
  if (error is! ApiException) return null; // lỗi lập trình / dữ liệu: không thử lại
  return retryCount < 3 ? Duration(milliseconds: 500 << retryCount) : null;
}
