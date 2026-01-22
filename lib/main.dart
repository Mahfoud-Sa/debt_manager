import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:abdoon/core/database/database_helper.dart';
import 'package:abdoon/features/settings/data/repositories/settings_repository.dart';
import 'package:abdoon/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:abdoon/features/items/domain/repositories/item_repository.dart';
import 'package:abdoon/features/items/presentation/cubit/items_cubit.dart';
import 'package:abdoon/features/bills/domain/repositories/bill_repository.dart';
import 'package:abdoon/features/bills/presentation/cubit/bills_cubit.dart';
import 'package:abdoon/presentation/screens/main_navigation_page.dart';
import 'package:abdoon/core/l10n/app_localizations.dart';
import 'package:abdoon/core/l10n/language_cubit.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  final settingsRepo = SettingsRepository(dbHelper);
  final itemsRepo = ItemsRepository(dbHelper);
  final billsRepo = BillRepository(dbHelper);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: settingsRepo),
        RepositoryProvider.value(value: itemsRepo),
        RepositoryProvider.value(value: billsRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LanguageCubit()),
          BlocProvider(
            create: (context) => SettingsCubit(settingsRepo)..loadSettings(),
          ),
          BlocProvider(create: (context) => ItemsCubit(itemsRepo)..loadItems()),
          BlocProvider(create: (context) => BillsCubit(billsRepo)..loadBills()),
        ],
        child: const AbdoonApp(),
      ),
    ),
  );
}

class AbdoonApp extends StatelessWidget {
  const AbdoonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp(
          title: 'Abdoon Bill Manager',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              primary: Colors.blue,
            ),
            useMaterial3: true,
            textTheme: GoogleFonts.outfitTextTheme(),
            appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
          ),
          home: const MainNavigationPage(),
        );
      },
    );
  }
}
