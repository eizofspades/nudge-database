import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme_service.dart';
import 'login_page.dart';
import 'submit_grievances_page.dart';
import 'my_grievances_page.dart';
import 'faq_page.dart';
import 'theme_page.dart';
import 'profile_page.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://qsflnwpmcnhpungglzpm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFzZmxud3BtY25ocHVuZ2dsenBtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkwOTc2MzMsImV4cCI6MjA4NDY3MzYzM30.y_0x0GcwTXuyOFqKPMgDvQLr8l3aJqka1jPTg_K8sLo',
  );

  runApp(const NudgeApp());
}

class NudgeApp extends StatelessWidget {
  const NudgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeService(),
      builder: (context, child) {
        final themeColor = ThemeService().primaryColor;
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'NUdge',
          theme: ThemeData(
            primaryColor: themeColor,
            colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.white,
              iconTheme: IconThemeData(color: themeColor),
              titleTextStyle: TextStyle(
                  color: themeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20
              ),
            ),
          ),
          home: const LoginPage(),
        );
      },
    );
  }
}

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final primaryColor = ThemeService().primaryColor;
    final isWhiteTheme = primaryColor == const Color(0xFFFFFFFF);

    final List<Widget> pages = [
      const HomeTab(),
      const ThemePage(),
      const ProfilePage(),
    ];

    return Scaffold(
      endDrawer: buildGlobalNotificationDrawer(context),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 3) {
            _showLogoutConfirmation(context);
          } else {
            setState(() {
              _selectedIndex = index;
            });
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: isWhiteTheme ? Colors.black : primaryColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.brush), label: 'Theme'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: 'Log Out'),
        ],
      ),
    );
  }

  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.0)),
          elevation: 10,
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.logout, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 20),
                const Text("Confirm Log Out", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 30),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginPage()), (route) => false);
                    },
                    child: const Text("Yes, log me out", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))]
                  ),
                  child: TextButton(
                    style: TextButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("No, go back", style: TextStyle(color: Color(0xFF42A5F5), fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget buildGlobalNotificationDrawer(BuildContext context) {
  final user = Supabase.instance.client.auth.currentUser;
  return Drawer(
    width: MediaQuery.of(context).size.width * 0.85,
    backgroundColor: Colors.white,
    child: ListenableBuilder(
        listenable: NotificationService(),
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Notifications",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const MyGrievancesPage()));
                      },
                      child: const Text("View all", style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Supabase.instance.client
                      .from('grievances')
                      .stream(primaryKey: ['id'])
                      .eq('user_id', user?.id ?? '')
                      .order('created_at', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No notifications yet.", style: TextStyle(color: Colors.grey)));

                    final notifications = snapshot.data!;

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final item = notifications[index];
                        final String id = item['id'].toString();
                        final status = item['status'] ?? 'Pending';
                        final title = item['title'] ?? 'Grievance Update';
                        final createdAt = DateTime.parse(item['created_at']);
                        final timeStr = DateFormat('dd MMM yyyy • hh:mm a').format(createdAt);
                        final bool isRead = NotificationService().readIds.contains(id);

                        String message = "";
                        IconData icon = Icons.info_outline;
                        Color color = Colors.blue;

                        if (status == 'Draft') {
                          message = "You have a saved draft: '$title'";
                          icon = Icons.edit_note;
                          color = Colors.orange;
                        } else if (status == 'Pending') {
                          message = "Your grievance '$title' has been submitted successfully.";
                          icon = Icons.mail_outline;
                        } else if (status == 'In Progress') {
                          message = "Your grievance '$title' is now In Progress.";
                          icon = Icons.description;
                        } else if (status == 'Resolved') {
                          message = "Grievance '$title' has been marked as Resolved.";
                          icon = Icons.assignment_turned_in;
                          color = Colors.green;
                        } else {
                          message = "Update on grievance '$title': Status is $status.";
                        }

                        return _buildNotificationItem(
                          icon: icon,
                          color: color,
                          title: message,
                          time: timeStr,
                          isRead: isRead,
                          onTap: () {
                            NotificationService().markAsRead(id);
                            Navigator.pop(context);
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyGrievancesPage()));
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }
    ),
  );
}

Widget _buildNotificationItem({required IconData icon, required Color color, required String title, required String time, required bool isRead, required VoidCallback onTap}) {
  return Column(
    children: [
      InkWell(
        onTap: onTap,
        child: Container(
          color: isRead ? Colors.transparent : Colors.grey.withOpacity(0.15),
          padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: Colors.white, size: 18)
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 13, fontWeight: isRead ? FontWeight.w500 : FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 5),
                    Text(time, style: TextStyle(fontSize: 11, color: isRead ? Colors.grey : Colors.grey.shade700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const Divider(height: 1),
    ],
  );
}

Widget buildGlobalNotificationIcon(BuildContext context) {
  final user = Supabase.instance.client.auth.currentUser;
  final primaryColor = ThemeService().primaryColor;
  final isWhiteTheme = primaryColor == const Color(0xFFFFFFFF);

  return StreamBuilder<List<Map<String, dynamic>>>(
    stream: Supabase.instance.client
        .from('grievances')
        .stream(primaryKey: ['id'])
        .eq('user_id', user?.id ?? ''),
    builder: (context, snapshot) {
      return ListenableBuilder(
          listenable: NotificationService(),
          builder: (context, _) {
            bool hasUnseen = false;
            List<String> currentIds = [];

            if (snapshot.hasData && snapshot.data != null) {
              currentIds = snapshot.data!.map((g) => g['id'].toString()).toList();
              hasUnseen = currentIds.any((id) => !NotificationService().seenIds.contains(id));
            }

            return Builder( // Added Builder to get context under Scaffold
              builder: (iconContext) {
                return GestureDetector(
                  onTap: () {
                    NotificationService().markAllAsSeen(currentIds);
                    Scaffold.of(iconContext).openEndDrawer();
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10)]
                        ),
                        child: Icon(Icons.notifications_none, color: isWhiteTheme ? Colors.blue : primaryColor),
                      ),
                      if (hasUnseen)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2)
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }
            );
          }
      );
    },
  );
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final primaryColor = ThemeService().primaryColor;
    final isWhiteTheme = primaryColor == const Color(0xFFFFFFFF);

    Color card1Color, card2Color, card3Color;
    if (isWhiteTheme) {
      card1Color = Colors.grey[400]!;
      card2Color = Colors.grey[600]!;
      card3Color = Colors.grey[800]!;
    } else {
      card2Color = primaryColor;
      card1Color = Color.lerp(primaryColor, Colors.white, 0.4) ?? primaryColor;
      card3Color = Color.lerp(primaryColor, Colors.black, 0.3) ?? primaryColor;
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hi Jazphel!',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isWhiteTheme ? Colors.black : primaryColor)),
                  Text('Good Afternoon', style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                ]),
                buildGlobalNotificationIcon(context),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
                decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: Icon(Icons.search, color: isWhiteTheme ? Colors.grey : primaryColor),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15)
                )
            ),
            const SizedBox(height: 25),
            Expanded(child: ListView(children: [
              _buildMenuCard(context, title: 'Submit\nGrievance', icon: Icons.upload_file, color: card1Color, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SubmitGrievancePage()))),
              const SizedBox(height: 15),
              _buildMenuCard(context, title: 'My\nGrievances', icon: Icons.folder_open, color: card2Color, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyGrievancesPage()))),
              const SizedBox(height: 15),
              _buildMenuCard(context, title: 'Need Help?\nFAQ\'s', icon: Icons.help_outline, color: card3Color, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FaqPage()))),
            ])),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, {required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color.withOpacity(0.9), color]),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))]
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2)),
          Icon(icon, size: 60, color: Colors.white.withOpacity(0.3)),
        ]),
      ),
    );
  }
}
