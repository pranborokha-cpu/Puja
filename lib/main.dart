import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'services/ad_free_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  final adFreeService = AdFreeService();
  await adFreeService.init();
  runApp(AllToolsApp(adFreeService: adFreeService));
}

class AllToolsApp extends StatefulWidget {
  final AdFreeService adFreeService;
  const AllToolsApp({super.key, required this.adFreeService});

  @override
  State<AllToolsApp> createState() => _AllToolsAppState();
}

class _AllToolsAppState extends State<AllToolsApp> {
  bool _isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'All Tools',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        useMaterial3: true,
      ),
      home: _TermsWrapper(
        child: HomeScreen(
          adFreeService: widget.adFreeService,
          isDarkMode: _isDarkMode,
          onToggleDarkMode: (val) => setState(() => _isDarkMode = val),
        ),
      ),
    );
  }
}

class _TermsWrapper extends StatefulWidget {
  final Widget child;
  const _TermsWrapper({required this.child});

  @override
  State<_TermsWrapper> createState() => _TermsWrapperState();
}

class _TermsWrapperState extends State<_TermsWrapper> {
  @override
  void initState() {
    super.initState();
    _checkTerms();
  }

  Future<void> _checkTerms() async {
    final prefs = await SharedPreferences.getInstance();
    final agreed = prefs.getBool('terms_agreed') ?? false;
    if (!agreed && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text('Terms and Conditions'),
            content: const SingleChildScrollView(
              child: Text(
                'Welcome to All tools!\n\nBefore using this app, please read and agree to our Terms and Conditions and Privacy Policy.',
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () async {
                  await prefs.setBool('terms_agreed', true);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('I Agree ->'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
