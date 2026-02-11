import 'package:flutter/material.dart';
import 'login_page.dart';

class AdminSettingsTab extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;
  final Function(bool) onThemeChanged;
  final Function(String) onFontSizeChanged;

  const AdminSettingsTab({
    super.key,
    required this.isDarkMode,
    required this.fontScale,
    required this.onThemeChanged,
    required this.onFontSizeChanged,
  });

  @override
  State<AdminSettingsTab> createState() => _AdminSettingsTabState();
}

class _AdminSettingsTabState extends State<AdminSettingsTab> {
  @override
  Widget build(BuildContext context) {
    Color cardColor = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.grey[800]!;
    Color sectionHeaderColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 25),

            // 1. PROFILE SECTION
            _sectionHeader("Profile Settings", sectionHeaderColor),
            Container(
              decoration: _boxDecoration(cardColor),
              child: Column(children: [
                _buildNavRow("Display Name", textColor, onTap: () {}),
                _buildDivider(),
                _buildInfoRow("Admin ID", "20217136", textColor),
              ]),
            ),
            const SizedBox(height: 25),

            // 2. APPEARANCE SECTION
            _sectionHeader("Appearance", sectionHeaderColor),
            Container(
              decoration: _boxDecoration(cardColor),
              child: Column(children: [
                _buildThemeRow(textColor),
                _buildDivider(),
                _buildNavRow("Font Size", textColor, icon: Icons.text_fields, onTap: () => _showFontSizeDialog()),
              ]),
            ),
            const SizedBox(height: 25),

            // 3. HELP & SUPPORT SECTION
            _sectionHeader("Help & Support", sectionHeaderColor),
            // FIX: Passes textColor to ensure visibility in Dark Mode
            _buildCategoryCard("Filing Grievances", Icons.edit_document, Colors.orange, cardColor, textColor),
            const SizedBox(height: 10),
            // RESTORED: Missing Privacy & Security section
            _buildCategoryCard("Privacy & Security", Icons.security, Colors.teal, cardColor, textColor),
            const SizedBox(height: 10),
            _buildNavRow("Emergency Line: (046) 416-4339", textColor, icon: Icons.phone, onTap: () {}),

            const SizedBox(height: 25),

            // 4. ACCOUNT ACTIONS
            _sectionHeader("Account Actions", sectionHeaderColor),
            Container(
              decoration: _boxDecoration(cardColor),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: Text(
                    "Log Out",
                    style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 15 * widget.fontScale
                    )
                ),
                onTap: () => _showLogoutConfirmation(context),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  Widget _buildHeader() => Row(children: [const Expanded(child: SizedBox()), Text("Settings", style: TextStyle(fontSize: 22 * widget.fontScale, fontWeight: FontWeight.bold, color: widget.isDarkMode ? Colors.white : Colors.blue)), const Expanded(child: Align(alignment: Alignment.centerRight, child: CircleAvatar(radius: 16, backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=11"))))]);

  Widget _sectionHeader(String text, Color color) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(text, style: TextStyle(fontSize: 14 * widget.fontScale, fontWeight: FontWeight.bold, color: color)));

  BoxDecoration _boxDecoration(Color color) => BoxDecoration(color: color, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))]);

  Widget _buildDivider() => Divider(height: 1, color: widget.isDarkMode ? Colors.grey[800] : Colors.grey[100], indent: 20, endIndent: 20);

  Widget _buildNavRow(String title, Color textColor, {IconData? icon, required VoidCallback onTap}) => ListTile(onTap: onTap, leading: icon != null ? Icon(icon, color: Colors.blue[300], size: 22) : null, title: Text(title, style: TextStyle(color: textColor, fontSize: 15 * widget.fontScale)), trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey));

  Widget _buildInfoRow(String title, String value, Color textColor) => ListTile(title: Text(title, style: TextStyle(color: textColor, fontSize: 15 * widget.fontScale)), trailing: Text(value, style: const TextStyle(color: Colors.grey)));

  // UPDATED: Now supports dynamic text color to fix Dark Mode invisibility
  Widget _buildCategoryCard(String title, IconData icon, Color iconColor, Color cardColor, Color textColor) {
    return Container(
      decoration: _boxDecoration(cardColor),
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
            title,
            style: TextStyle(
                color: textColor, // Ensures text turns white in Dark Mode
                fontSize: 15 * widget.fontScale,
                fontWeight: FontWeight.w500
            )
        ),
        trailing: Icon(Icons.chevron_right, size: 20, color: textColor.withOpacity(0.5)),
        onTap: () {},
      ),
    );
  }

  Widget _buildThemeRow(Color textColor) => ListTile(leading: Icon(Icons.palette_outlined, color: Colors.blue[300]), title: Text("Dark Mode", style: TextStyle(color: textColor, fontSize: 15 * widget.fontScale)), trailing: Switch(value: widget.isDarkMode, onChanged: (val) => widget.onThemeChanged(val), activeColor: Colors.blue));

  void _showFontSizeDialog() {
    showDialog(context: context, builder: (context) => SimpleDialog(title: const Text("Select Font Size"), children: ["Small", "Medium", "Large"].map((size) => SimpleDialogOption(onPressed: () { widget.onFontSizeChanged(size); Navigator.pop(context); }, child: Text(size))).toList()));
  }

  void _showLogoutConfirmation(BuildContext context) {
    Color dialogBg = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black87;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.0)),
          backgroundColor: dialogBg,
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                // Stylized Gradient Icon
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF42A5F5), Color(0xFF1565C0)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: const Icon(Icons.logout, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 20),
                Text("Confirm Log Out", style: TextStyle(fontSize: 22 * widget.fontScale, fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 30),
                // Gradient Confirm Button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF42A5F5), Color(0xFF1976D2)]),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginPage()), (route) => false);
                    },
                    child: Text("Yes, log me out", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16 * widget.fontScale)),
                  ),
                ),
                const SizedBox(height: 15),
                // Stylized Cancel Button
                Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? Colors.grey[900] : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: widget.isDarkMode ? Colors.grey[800]! : const Color(0xFFEEEEEE)),
                  ),
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text("No, go back", style: TextStyle(color: const Color(0xFF42A5F5), fontSize: 16 * widget.fontScale)),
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