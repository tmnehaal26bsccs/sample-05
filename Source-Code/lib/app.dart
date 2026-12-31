import 'package:material_ui/material_ui.dart';

import 'screens/auth_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/my_home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/sits_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class HomeSitterApp extends StatefulWidget {
  const HomeSitterApp({super.key});

  @override
  State<HomeSitterApp> createState() => _HomeSitterAppState();
}

class _HomeSitterAppState extends State<HomeSitterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  final AuthService _authService = AuthService();

  AuthAccount? _currentUser;
  bool _loadingSession = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final user = await _authService.loadCurrentUser();
    if (!mounted) return;
    setState(() {
      _currentUser = user;
      _loadingSession = false;
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() {
      _currentUser = null;
      _selectedIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loadingSession) {
      body = const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else if (_currentUser == null) {
      body = AuthScreen(
        authService: _authService,
        onAuthenticated: (account) => setState(() => _currentUser = account),
      );
    } else {
      final user = _currentUser!;
      final destinations = <Widget>[
        HomeScreen(onNavigateToTab: (index) => setState(() => _selectedIndex = index)),
        const SitsScreen(),
        MyHomeScreen(canManageHome: user.role.canManageHome),
        const CalendarScreen(),
        const MessagesScreen(),
        ProfileScreen(
          account: user,
          authService: _authService,
          onAccountUpdated: (updated) => setState(() => _currentUser = updated),
          onLogout: _logout,
        ),
      ];

      body = Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              selectedIcon: Icon(Icons.swap_horiz),
              label: 'Sits',
            ),
            NavigationDestination(
              icon: Icon(Icons.house_outlined),
              selectedIcon: Icon(Icons.house),
              label: 'My Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: 'Calendar',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Messages',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      );
    }

    return MaterialApp(
      title: 'HomeSitter',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: body,
    );
  }
}
