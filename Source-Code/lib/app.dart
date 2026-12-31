import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'theme/app_theme.dart';

class TevoraApp extends StatelessWidget {
  const TevoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppConstants.appName,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 8),
              Text(AppConstants.tagline),
            ],
          ),
        ),
      ),
    );
  }
}
