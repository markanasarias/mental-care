import 'package:flutter/material.dart';
import 'package:mentalcare/presentation/screens/dashboard/index.dart';
import 'package:mentalcare/presentation/screens/activities/activities.dart';
import 'package:mentalcare/presentation/screens/settings/page/index.dart';
import 'package:mentalcare/presentation/widgets/appbar/global_appbar.dart';
import 'package:mentalcare/presentation/widgets/navbar/global_navbar.dart';


class Home extends StatefulWidget {
  final int initialIndex; // Add this line
  const Home({super.key, this.initialIndex = 0}); // Default to 0

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _pages = [
    DashboardPage(),
    Activities(),
    Settings(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const GlobalAppBar(),
      body: _pages[_currentIndex],
      bottomNavigationBar: GlobalBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
      ),
    );
  }
}