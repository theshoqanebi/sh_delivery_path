import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tracking_screen.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _arabic = false;
  bool _dark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'sh_delivery_path example',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(_dark ? Brightness.dark : Brightness.light),
      // The locale sets the text direction, and the language in which
      // DeliveryPath announces each stop's state.
      locale: Locale(_arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: TrackingScreen(
        arabic: _arabic,
        onToggleLanguage: () => setState(() => _arabic = !_arabic),
        onToggleTheme: () => setState(() => _dark = !_dark),
      ),
    );
  }
}
