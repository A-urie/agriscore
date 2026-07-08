import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/services/local_storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/credit_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/online_status_provider.dart';
import 'providers/parcelle_provider.dart';
import 'providers/recolte_provider.dart';
import 'providers/score_provider.dart';
import 'providers/sync_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/chat_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.init();
  runApp(const AgriScoreApp());
}

class AgriScoreApp extends StatelessWidget {
  const AgriScoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) {
          final cp = CreditProvider();
          cp.loadAllCredits();
          return cp;
        }),
        ChangeNotifierProvider(create: (_) {
          final sp = ScoreProvider();
          sp.loadHistory();
          return sp;
        }),
        ChangeNotifierProvider(create: (_) {
          final pp = ParcelleProvider();
          pp.loadParcelles();
          return pp;
        }),
        ChangeNotifierProvider(create: (_) {
          final rp = RecolteProvider();
          rp.loadRecoltes();
          return rp;
        }),
        ChangeNotifierProvider(create: (_) {
          final lp = LocaleProvider();
          lp.init();
          return lp;
        }),
        ChangeNotifierProvider(create: (_) {
          final tp = ThemeProvider();
          tp.init();
          return tp;
        }),
        ChangeNotifierProvider(create: (_) {
          final osp = OnlineStatusProvider();
          osp.init();
          return osp;
        }),
        ChangeNotifierProvider(create: (_) {
          final sp = SyncProvider();
          sp.init();
          return sp;
        }),
        ChangeNotifierProvider(create: (_) {
          final cp = ChatProvider();
          cp.load();
          return cp;
        }),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProv, _) => MaterialApp.router(
          title: 'AgriScore',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProv.mode,
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
