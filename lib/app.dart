import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/new_password_screen.dart';
import 'widgets/require_auth.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildPurpleTheme() {
    // Esquema de cores baseado em roxo
    final scheme = ColorScheme.fromSeed(
      seedColor: Colors.purple,
      // Você pode deixar o brilho em claro; se quiser mais contraste, teste dark:
      // brightness: Brightness.dark,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,

      // AppBar roxa com texto/ícones em branco
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        centerTitle: true,
        elevation: 0,
      ),

      // FAB roxo
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
      ),

      // Botões alinhados ao roxo
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withOpacity(0.3),
          disabledForegroundColor: scheme.onPrimary.withOpacity(0.7),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
        ),
      ),

      // Inputs com foco/realce roxo
      inputDecorationTheme: InputDecorationTheme(
        border: const OutlineInputBorder(),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        floatingLabelStyle: TextStyle(color: scheme.primary),
      ),

      // SnackBar roxa flutuante
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.primary,
        contentTextStyle: TextStyle(color: scheme.onPrimary),
        behavior: SnackBarBehavior.floating,
      ),

      // Switch / Checkbox / Radio usando roxo
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? scheme.primary.withOpacity(0.5) : null,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
      ),

      // Slider em roxo
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
        valueIndicatorColor: scheme.primary,
      ),

    
      
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Senha App',
      debugShowCheckedModeBanner: false,
      theme: _buildPurpleTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/intro': (_) => const IntroScreen(),
        '/login': (_) => const LoginScreen(),
        '/home': (_) => const RequireAuth(child: HomeScreen()),
        '/new-password': (_) => const RequireAuth(child: NewPasswordScreen()),
      },
    );
  }
}