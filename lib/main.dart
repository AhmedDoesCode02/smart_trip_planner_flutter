import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_constants.dart';
import 'presentation/pages/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize logging
  // AppLogger.info('Starting ${AppConstants.appName} v${AppConstants.appVersion}');
  
  // Temporarily commented out database initialization to fix compilation errors
  // try {
  //   // Initialize database
  //   AppLogger.info('Initializing database...');
  //   final database = LocalDatabase.instance;
  //   await database.database; // This will initialize the database
  //   await database.migrate(); // Run any necessary migrations
  //   
  //   AppLogger.info('Database initialized successfully');
  // } catch (error) {
  //   AppLogger.error('Failed to initialize database', error);
  //   // Continue anyway - the app can still work with limited functionality
  // }
  
  runApp(
    const ProviderScope(
      child: TripsApp(),
    ),
  );
}

class TripsApp extends StatelessWidget {
  const TripsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        fontFamily: 'Inter',
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
      ),
      home: const HomeScreen(),
    );
  }
}



