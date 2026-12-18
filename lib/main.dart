import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'invoices_page.dart';
import 'auth_gate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
  runApp(const ProviderScope(child: FatouraApp()));
}

const _text = TextTheme(
  titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
  titleMedium: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
  titleSmall: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
  bodyLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  bodyMedium: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600),
  bodySmall: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
  labelLarge: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
);

class FatouraApp extends StatelessWidget {
  const FatouraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'فاتورة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        scaffoldBackgroundColor: const Color(0xFFF5F8F8),
        textTheme: _text,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        listTileTheme: const ListTileThemeData(
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            textStyle:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const _ConnectivityShell(child: AuthGate()),
    );
  }
}
class _ConnectivityShell extends StatelessWidget {
  const _ConnectivityShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ConnectivityResult>>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snap) {
        final results = snap.data ?? const [ConnectivityResult.wifi];
        final offline =
            results.every((r) => r == ConnectivityResult.none);
        return Column(
          children: [
            if (offline)
              Material(
                color: Colors.orange.shade800,
                child: const SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Text(
                      'مفيش نت — التعديلات هتتزامن لما يرجع',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}