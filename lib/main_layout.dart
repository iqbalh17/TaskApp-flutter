import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/todo_page.dart';
import 'pages/note_page.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0; // 0 = Beranda, 1 = Tugas, 2 = Catatan

  void gantiHalaman(int indexBaru) {
    setState(() {
      _currentIndex = indexBaru;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final List<Widget> pages = [
      HomePage(onMenuSelected: gantiHalaman), 
      const TodoPage(),                      
      const NotePage(),                     
    ];

    return Scaffold(
      body: pages[_currentIndex],
      
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: gantiHalaman, // Dipanggil saat tombol bawah ditekan
        backgroundColor: Colors.white,
        elevation: 5,
        indicatorColor: colorScheme.primaryContainer,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_rounded),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.sticky_note_2_rounded),
            label: 'Catatan',
          ),
        ],
      ),
    );
  }
}