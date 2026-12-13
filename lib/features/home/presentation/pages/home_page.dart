import 'package:cartelera_cinemex/core/constants/app_constants.dart';
import 'package:cartelera_cinemex/core/widgets/dulceria.dart';
import 'package:cartelera_cinemex/features/movies/presentation/pages/movies_tab.dart';
import 'package:cartelera_cinemex/features/upcoming/presentation/upcoming_tab.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? AppConstants.appName : 'Próximos estrenos'),
        bottom: const StripeBand(),
      ),
      body: IndexedStack(
        index: _tab,
        children: const [MoviesTab(), UpcomingTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_movies_outlined),
            selectedIcon: Icon(Icons.local_movies),
            label: 'Cartelera',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: 'Estrenos',
          ),
        ],
      ),
    );
  }
}
