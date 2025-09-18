import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/providers.dart';
import 'theme/app_theme.dart';
import 'navigation/navigation.dart';

void main() {
  runApp(const CooperateNeighbourhoodApp());
}

class CooperateNeighbourhoodApp extends StatelessWidget {
  const CooperateNeighbourhoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => HelpRequestProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
      ],
      child: MaterialApp(
        title: 'Komşu Yardımlaşması',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AppWrapper(),
      ),
    );
  }
}

class AppWrapper extends StatefulWidget {
  const AppWrapper({super.key});

  @override
  State<AppWrapper> createState() => _AppWrapperState();
}

class _AppWrapperState extends State<AppWrapper> {
  bool _isCheckingSetup = true;
  bool _isSetupCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkUserSetup();
  }

  Future<void> _checkUserSetup() async {
    final userProvider = context.read<UserProvider>();
    
    // Check if user setup is completed
    final isCompleted = await userProvider.isUserSetupCompleted();
    
    if (isCompleted) {
      // Load user data from preferences
      await userProvider.loadUserFromPreferences();
    }
    
    setState(() {
      _isSetupCompleted = isCompleted;
      _isCheckingSetup = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingSetup) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        if (_isSetupCompleted && userProvider.isAuthenticated) {
          return const MainNavigationPage();
        } else if (_isSetupCompleted && !userProvider.isAuthenticated) {
          return const AuthPage();
        } else {
          return const UserSetupPage();
        }
      },
    );
  }
}
