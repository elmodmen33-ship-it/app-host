import 'package:flutter/material';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/url_setup_screen.dart';
import 'screens/webview_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final String? savedUrl = prefs.getString('server_url');

  runApp(ServerHubApp(initialUrl: savedUrl));
}

class ServerHubApp extends StatelessWidget {
  final String? initialUrl;

  const ServerHubApp({super.key, this.initialUrl});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Server Hub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B0616), // نفس لون خلفية الموقع
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF8B5CF6), // البنفسجي الأساسي
          secondary: Color(0xFFA855F7),
          surface: Color(0xFF150E28),
          background: Color(0xFF0B0616),
        ),
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      home: initialUrl != null && initialUrl!.isNotEmpty
          ? WebViewScreen(serverUrl: initialUrl!)
          : const UrlSetupScreen(),
    );
  }
}
