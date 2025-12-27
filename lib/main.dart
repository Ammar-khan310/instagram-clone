import 'package:flutter/material.dart';
import 'services/data_service.dart';
import 'screens/feed_screen.dart';
import 'screens/search_screen.dart';
import 'screens/create_post_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dataService = DataService();
  await dataService.init();
  runApp(MyApp(dataService: dataService));
}

class MyApp extends StatelessWidget {
  final DataService dataService;

  const MyApp({Key? key, required this.dataService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Instagram Clone',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: MainScreen(dataService: dataService),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  final DataService dataService;

  const MainScreen({Key? key, required this.dataService}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      FeedScreen(dataService: widget.dataService),
      SearchScreen(dataService: widget.dataService),
      SizedBox(), // Placeholder for create post
      SizedBox(), // Placeholder for likes
      ProfileScreen(dataService: widget.dataService),
    ];
  }

  void _onNavItemTapped(int index) {
    if (index == 2) {
      // Create post
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CreatePostScreen(dataService: widget.dataService),
        ),
      ).then((result) {
        if (result == true) {
          setState(() {
            // Refresh feed
            _screens[0] = FeedScreen(dataService: widget.dataService);
          });
        }
      });
    } else if (index == 3) {
      // Likes - show placeholder
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Activity feed coming soon')));
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box_outlined),
            activeIcon: Icon(Icons.add_box),
            label: 'Create',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            activeIcon: Icon(Icons.favorite),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
