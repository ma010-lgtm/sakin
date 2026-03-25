import 'package:flutter/material.dart';
import 'screens/main_layout.dart';
import 'app_theme.dart'; // Importamos tus temas

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder reconstruye la app entera cuando cambias el tema
    return ValueListenableBuilder<AppPalette>(
      valueListenable: ThemeManager.currentPalette,
      builder: (context, currentPalette, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Muslim Planner',
          // Aquí inyectamos el combo de tipografías y el color actual
          theme: AppTheme.buildTheme(
            palette: currentPalette,
            typographyCombo:
                AppTypography
                    .vogueCombo, // Usaremos la fuente Vogue para probar
          ),
          home: const MainLayout(),
        );
      },
    );
  }
}
