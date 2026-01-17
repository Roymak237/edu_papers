// main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

// Import all the split files
import 'app_state.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/api_service.dart';
import 'colors.dart';

void main() {
  // Test backend connection on app start
  ApiService.testBackendConnection();
  
  // Ensure high performance rendering
  WidgetsFlutterBinding.ensureInitialized();
  // Set preferred refresh rate for smoother animations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  // Enable edge-to-edge display
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(
    ChangeNotifierProvider(
      create: (context) => AppState(),
      child: const EduPapersApp(),
    ),
  );
}

class EduPapersApp extends StatelessWidget {
  const EduPapersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            // Ensure proper scaling on all devices including Tecno Spark 40
            textScaleFactor: 1.0, // Prevent text scaling issues
            boldText: false, // Prevent bold text accessibility setting from affecting design
          ),
          child: MaterialApp(
          title: 'EduPapers',
          debugShowCheckedModeBanner: false,
          // Optimize rendering for different screen sizes
          builder: (context, child) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    // Ensure consistent layout across different screen sizes
                    size: Size(constraints.maxWidth, constraints.maxHeight),
                  ),
                  child: child!,
                );
              },
            );
          },
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: EduColors.primaryBlue,
              brightness: Brightness.light,
            ).copyWith(
              primary: EduColors.primaryBlue,
              secondary: EduColors.secondaryTeal,
              surface: EduColors.surface,
              surfaceContainerHighest: EduColors.background,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: EduColors.primaryBlue,
              foregroundColor: Colors.white,
              elevation: 2,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: EduColors.surface,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: EduColors.primaryBlue,
                foregroundColor: Colors.white,
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: EduColors.primaryBlue,
                side: const BorderSide(color: EduColors.primaryBlue),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: EduColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.outline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.outline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.primaryBlue, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.error),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: EduColors.primaryBlue,
              brightness: Brightness.dark,
            ).copyWith(
              primary: EduColors.primaryBlue,
              secondary: EduColors.secondaryTeal,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey.shade900,
              foregroundColor: Colors.white,
              elevation: 2,
              centerTitle: false,
            ),
            cardTheme: CardThemeData(
              color: Colors.grey.shade800,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey.shade800,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade600),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade600),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.primaryBlue, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: EduColors.error),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: appState.onboardingCompleted ? const LoginScreen() : const OnboardingScreen(),
          ),
        );
      },
    );
  }
}
