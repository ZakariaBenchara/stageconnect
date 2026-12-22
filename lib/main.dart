import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import 'providers/applications_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/certifications_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/offers_provider.dart';
import 'providers/subscription_provider.dart';
import 'routes.dart';
import 'screens/applications_tracking_screen.dart';
import 'screens/certifications_screen.dart';
import 'screens/cv_gate_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/offers_list_screen.dart';

void main() {
  runApp(const StageConnectApp());
}

class StageConnectApp extends StatelessWidget {
  const StageConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => OffersProvider()),
        ChangeNotifierProxyProvider<OffersProvider, FavoritesProvider>(
          create: (_) => FavoritesProvider(),
          update: (_, offersProvider, favoritesProvider) {
            favoritesProvider!.updateOffersProvider(offersProvider);
            return favoritesProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (context) => ApplicationsProvider(
            offersProvider: context.read<OffersProvider>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => CertificationsProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
      ],
      child: MaterialApp(
        title: 'StageConnect',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const LoginScreen(),
      ),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  @override
  void initState() {
    super.initState();
    MainTabs.current.value = MainTabs.home;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onShowOffers: () => MainTabs.current.value = MainTabs.offers),
      const OffersListScreen(),
      FavoritesScreen(
        onSeeOffers: () => MainTabs.current.value = MainTabs.offers,
      ),
      const ApplicationsTrackingScreen(),
      const CertificationsScreen(),
      const CvGateScreen(),
    ];

    return ValueListenableBuilder<int>(
      valueListenable: MainTabs.current,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => MainTabs.current.value = i,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work),
              label: 'Offres',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favoris',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Suivi',
            ),
            NavigationDestination(
              icon: Icon(Icons.workspace_premium_outlined),
              selectedIcon: Icon(Icons.workspace_premium),
              label: 'Certifications',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Plus / CV',
            ),
          ],
        ),
      ),
    );
  }
}