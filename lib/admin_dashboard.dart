import 'package:flutter/material.dart';
import 'login_page.dart';
import 'admin_list.dart';
import 'admin_stats.dart';
import 'admin_settings.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  bool _isDarkMode = false;
  double _fontScale = 1.0;

  void _toggleTheme(bool isDark) => setState(() => _isDarkMode = isDark);
  void _setFontSize(String size) => setState(() => _fontScale = size == "Small" ? 0.85 : (size == "Large" ? 1.15 : 1.0));

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return AdminHomeTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 1:
        return AdminListTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 2:
        return AdminStatsTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 3:
        return AdminSettingsTab(
          isDarkMode: _isDarkMode,
          fontScale: _fontScale,
          onThemeChanged: _toggleTheme,
          onFontSizeChanged: _setFontSize,
        );
      default:
        return const Center(child: Text("Page Not Found"));
    }
  }

  @override
  Widget build(BuildContext context) {
    Color navBarColor = _isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color navItemColor = _isDarkMode ? Colors.white : Colors.grey[400]!;

    return Scaffold(
      backgroundColor: _isDarkMode ? const Color(0xFF121212) : Colors.white,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: navBarColor,
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: navItemColor,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'List'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
} // End of _AdminDashboardState

// --- FIXED: AdminHomeTab Class Definition ---
class AdminHomeTab extends StatelessWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminHomeTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  Widget build(BuildContext context) {
    Color titleColor = isDarkMode ? Colors.white : Colors.blue;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(Icons.description, color: Colors.blue, size: 28),
                  ),
                ),
                Text(
                  "Home",
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 22 * fontScale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Icon(Icons.notifications_none, color: Colors.blue, size: 28),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: _buildStatCard(title: "Total\nGrievances", count: "153")),
                  const SizedBox(height: 15),
                  Expanded(child: _buildStatCard(title: "High\nUrgency", count: "04")),
                  const SizedBox(height: 15),
                  Expanded(child: _buildBreakdownCard()),
                  const SizedBox(height: 15),
                  Expanded(child: _buildStatCard(title: "Resolved\nGrievances", count: "75")),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required String title, required String count}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(color: Colors.white, fontSize: 20 * fontScale, fontWeight: FontWeight.bold)),
          Text(count, style: TextStyle(color: Colors.white, fontSize: 36 * fontScale, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildBreakdownCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(child: Text("Pending\nGrievances", style: TextStyle(color: Colors.white, fontSize: 20 * fontScale, fontWeight: FontWeight.bold))),
          Column(
            children: [
              Text("Low: 125", style: TextStyle(color: Colors.white, fontSize: 12 * fontScale)),
              Text("Medium: 24", style: TextStyle(color: Colors.white, fontSize: 12 * fontScale)),
              Text("High: 04", style: TextStyle(color: Colors.white, fontSize: 12 * fontScale)),
            ],
          )
        ],
      ),
    );
  }
}