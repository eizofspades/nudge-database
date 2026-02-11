import 'package:flutter/material.dart';

class AdminHelpTab extends StatelessWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminHelpTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  Widget build(BuildContext context) {
    Color bgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    Color textColor = isDarkMode ? Colors.white : const Color(0xFF2D3142);
    Color titleColor = isDarkMode ? Colors.white : Colors.blue;
    Color subTextColor = isDarkMode ? Colors.grey[400]! : Colors.grey[600]!;
    Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Container(
      color: bgColor,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- UNIFORM HEADER START ---
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Icon(Icons.help_outline, color: Colors.blue, size: 28),
                    ),
                  ),
                  Text(
                    "Help Center",
                    style: TextStyle(
                      fontSize: 22 * fontScale,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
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
              // --- UNIFORM HEADER END ---

              Container(
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
                child: TextField(
                  style: TextStyle(color: textColor),
                  decoration: InputDecoration(
                    hintText: 'Search for help...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: const Icon(Icons.search, color: Colors.blue),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text("Help Categories", style: TextStyle(fontSize: 16 * fontScale, fontWeight: FontWeight.bold, color: subTextColor)),
              const SizedBox(height: 15),
              _buildCategoryCard("Getting Started", "8 articles", Icons.flag, Colors.blue, const Color(0xFFE3F2FD), isDarkMode),
              const SizedBox(height: 12),
              _buildCategoryCard("Filing Grievances", "12 articles", Icons.edit_document, const Color(0xFFFFA726), const Color(0xFFFFF3E0), isDarkMode),
              const SizedBox(height: 12),
              _buildCategoryCard("Account & Settings", "6 articles", Icons.settings, const Color(0xFF7E57C2), const Color(0xFFEDE7F6), isDarkMode),
              const SizedBox(height: 12),
              _buildCategoryCard("Privacy & Security", "12 articles", Icons.security, const Color(0xFF26A69A), const Color(0xFFE0F2F1), isDarkMode),
              const SizedBox(height: 30),
              Text("FAQ", style: TextStyle(fontSize: 16 * fontScale, fontWeight: FontWeight.bold, color: subTextColor)),
              const SizedBox(height: 10),
              Container(decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))]), child: Column(children: [_buildFAQTile("How do I assign a grievance?", textColor, fontScale), Divider(height: 1, color: Colors.grey[200]), _buildFAQTile("How do I change status?", textColor, fontScale), Divider(height: 1, color: Colors.grey[200]), _buildFAQTile("What are urgency levels?", textColor, fontScale)])),
              const SizedBox(height: 30),
              Text("Support", style: TextStyle(fontSize: 16 * fontScale, fontWeight: FontWeight.bold, color: subTextColor)),
              const SizedBox(height: 10),
              Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))]), child: Column(children: [Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.phone_in_talk, color: Colors.blue, size: 24)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("Emergency Line", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15 * fontScale, color: textColor)), Text("(046) 416-4339", style: TextStyle(color: subTextColor, fontSize: 13 * fontScale))]))]), const SizedBox(height: 20), Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.computer, color: Colors.blue, size: 24)), const SizedBox(width: 15), Expanded(child: Text("IT Department", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15 * fontScale, color: textColor))), Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(8)), child: Row(children: [Text("Send Email", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 12 * fontScale)), const SizedBox(width: 5), const Icon(Icons.chevron_right, size: 16, color: Colors.blue)]))])])),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, String subtitle, IconData icon, Color iconColor, Color bgColor, bool isDark) {
    Color finalBgColor = isDark ? iconColor.withOpacity(0.15) : bgColor;
    Color finalTitleColor = isDark ? Colors.white : const Color(0xFF2D3142);
    Color finalSubColor = isDark ? Colors.grey[400]! : Colors.grey[600]!;
    return Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: finalBgColor, borderRadius: BorderRadius.circular(16)), child: Row(children: [Container(padding: const EdgeInsets.all(10), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: Icon(icon, color: iconColor, size: 24)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16 * fontScale, color: finalTitleColor)), Text(subtitle, style: TextStyle(color: finalSubColor, fontSize: 12 * fontScale))])), Icon(Icons.chevron_right, color: isDark ? Colors.grey[400] : Colors.grey[500])]));
  }
  Widget _buildFAQTile(String title, Color textColor, double fontScale) {
    return ListTile(title: Text(title, style: TextStyle(color: textColor, fontSize: 14 * fontScale, fontWeight: FontWeight.w500)), trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20), onTap: () {});
  }
}