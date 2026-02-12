import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'notification_service.dart';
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

  @override
  Widget build(BuildContext context) {
    Color navBarColor = _isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color navItemColor = _isDarkMode ? Colors.white : Colors.grey[400]!;

    return Scaffold(
      backgroundColor: _isDarkMode ? const Color(0xFF121212) : Colors.white,
      // The endDrawer serves as the real-time notification center
      endDrawer: _buildAdminNotificationDrawer(context),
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

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0: return AdminHomeTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 1: return AdminListTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 2: return AdminStatsTab(isDarkMode: _isDarkMode, fontScale: _fontScale);
      case 3: return AdminSettingsTab(isDarkMode: _isDarkMode, fontScale: _fontScale, onThemeChanged: _toggleTheme, onFontSizeChanged: _setFontSize);
      default: return const Center(child: Text("Page Not Found"));
    }
  }

  // --- REAL-TIME NOTIFICATION DRAWER ---
  Widget _buildAdminNotificationDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: _isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Column(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text("Recent Grievances", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.blue)),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              // Real-time stream from Supabase
              stream: Supabase.instance.client.from('grievances').stream(primaryKey: ['id']).order('created_at', ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final data = snapshot.data!;
                return ListView.separated(
                  itemCount: data.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = data[index];
                    final id = item['id'].toString();

                    return ListenableBuilder(
                        listenable: NotificationService(),
                        builder: (context, _) {
                          final bool isRead = NotificationService().readIds.contains(id);
                          return ListTile(
                            onTap: () => NotificationService().markAsRead(id),
                            tileColor: isRead ? Colors.transparent : Colors.blue.withOpacity(0.05),
                            leading: CircleAvatar(backgroundColor: Colors.blue.withOpacity(0.1), child: const Icon(Icons.assignment_turned_in_rounded, color: Colors.blue, size: 20)),
                            title: Text(item['student_name'] ?? "New Grievance", style: TextStyle(color: _isDarkMode ? Colors.white : Colors.black, fontWeight: isRead ? FontWeight.normal : FontWeight.bold, fontSize: 13)),
                            subtitle: Text(item['title'] ?? "No Title", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                            trailing: Text(DateFormat('hh:mm a').format(DateTime.parse(item['created_at'])), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          );
                        }
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- ADMIN HOME TAB ---
class AdminHomeTab extends StatelessWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminHomeTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  Widget build(BuildContext context) {
    Color titleColor = isDarkMode ? Colors.white : Colors.blue;

    return SafeArea(
      child: StreamBuilder<List<Map<String, dynamic>>>(
        // Connect stats to database columns: urgency, status, and created_at
        stream: Supabase.instance.client.from('grievances').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          String total = "00", high = "00", resolved = "00";
          String pLow = "00", pMed = "00", pHigh = "00";
          List<String> currentIds = [];

          if (snapshot.hasData && snapshot.data != null) {
            final data = snapshot.data!;
            currentIds = data.map((g) => g['id'].toString()).toList();
            total = data.length.toString().padLeft(2, '0');
            high = data.where((g) => g['urgency'] == 'High').length.toString().padLeft(2, '0');
            resolved = data.where((g) => g['status'] == 'Resolved').length.toString().padLeft(2, '0');
            final pList = data.where((g) => g['status'] == 'Pending').toList();
            pLow = pList.where((g) => g['urgency'] == 'Low').length.toString().padLeft(2, '0');
            pMed = pList.where((g) => g['urgency'] == 'Medium').length.toString().padLeft(2, '0');
            pHigh = pList.where((g) => g['urgency'] == 'High').length.toString().padLeft(2, '0');
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(child: Align(alignment: Alignment.centerLeft, child: Icon(Icons.description, color: Colors.blue, size: 28))),
                    Text("Home", style: TextStyle(color: titleColor, fontSize: 22 * fontScale, fontWeight: FontWeight.bold)),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _buildNotificationIcon(context, currentIds),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    children: [
                      _buildStatCard(title: "Total\nGrievances", count: total),
                      const SizedBox(height: 15),
                      _buildStatCard(title: "High\nUrgency", count: high),
                      const SizedBox(height: 15),
                      _buildBreakdownCard(pLow, pMed, pHigh),
                      const SizedBox(height: 15),
                      _buildStatCard(title: "Resolved\nGrievances", count: resolved),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- FIXED: CLICKABLE NOTIFICATION ICON ---
  Widget _buildNotificationIcon(BuildContext context, List<String> currentIds) {
    return ListenableBuilder(
      listenable: NotificationService(),
      builder: (context, _) {
        bool hasUnseen = currentIds.any((id) => !NotificationService().seenIds.contains(id));

        // Builder provides the context required to find the Scaffold for the Drawer
        return Builder(
          builder: (iconContext) {
            return GestureDetector(
              onTap: () {
                // Mark IDs as seen in local storage
                NotificationService().markAllAsSeen(currentIds);
                // Open the right-side notification drawer
                Scaffold.of(iconContext).openEndDrawer();
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none, color: Colors.blue, size: 28),
                  if (hasUnseen)
                    Positioned(
                      right: 0, top: 0,
                      child: Container(
                        width: 10, height: 10,
                        decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.5)),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard({required String title, required String count}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(title, style: TextStyle(color: Colors.white, fontSize: 20 * fontScale, fontWeight: FontWeight.bold)),
        Text(count, style: TextStyle(color: Colors.white, fontSize: 36 * fontScale, fontWeight: FontWeight.bold)),
      ]),
    );
  }

  Widget _buildBreakdownCard(String low, String medium, String high) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]), borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text("Pending Grievances", style: TextStyle(color: Colors.white, fontSize: 20 * fontScale, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _buildStatItem("Low", low),
          _buildDivider(),
          _buildStatItem("Medium", medium),
          _buildDivider(),
          _buildStatItem("High", high, isHigh: true),
        ]),
      ]),
    );
  }

  Widget _buildStatItem(String label, String count, {bool isHigh = false}) {
    return Column(children: [
      Text(count, style: TextStyle(color: Colors.white, fontSize: (isHigh ? 26 : 22) * fontScale, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(label, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12 * fontScale)),
    ]);
  }

  Widget _buildDivider() => Container(height: 30, width: 1, color: Colors.white.withOpacity(0.3));
}