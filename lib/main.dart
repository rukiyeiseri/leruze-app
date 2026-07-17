import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/themes/app_theme.dart';
import 'features/boykot/logic/boycott_cubit.dart';
import 'features/boykot_dedektif/logic/boycott_dedektif_cubit.dart';
import 'features/harcama/logic/expense_cubit.dart';
import 'features/promise/logic/promise_cubit.dart';
import 'features/splash/presentation/pages/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  debugPrint("Firebase initialized successfully");
  await dotenv.load(fileName: '.env');
  await MobileAds.instance.initialize();
  await initializeDateFormatting('tr_TR', null);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const ConsciousFinanceApp());
}

class ConsciousFinanceApp extends StatelessWidget {
  const ConsciousFinanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => BoycottCubit()),
        BlocProvider(create: (_) => BoycottDedektifCubit()..loadBrands()),
        BlocProvider(create: (_) => ExpenseCubit()),
        BlocProvider(create: (_) => PromiseCubit()..loadPromises()),
      ],
      child: MaterialApp(
        title: 'Leruze',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('tr', 'TR'),
        home: const SplashScreen(),
      ),
    );
  }
}
