import 'package:flutter/material.dart';

class AdminStatsTab extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminStatsTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  State<AdminStatsTab> createState() => _AdminStatsTabState();
}

class _AdminStatsTabState extends State<AdminStatsTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    Color cardColor = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    Color titleColor = widget.isDarkMode ? Colors.white : Colors.blue;
    Color subTextColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      color: bgColor,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  // --- UNIFORM HEADER START ---
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(Icons.bar_chart_rounded, color: Colors.blue, size: 28),
                        ),
                      ),
                      Text(
                        "Statistics",
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 22 * widget.fontScale,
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
                  // --- UNIFORM HEADER END ---

                  Container(
                    decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]),
                    child: TextField(
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Search stats...',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: const Icon(Icons.search, color: Colors.blue), // Blue Icon
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Container(height: 50, margin: const EdgeInsets.symmetric(horizontal: 20), decoration: BoxDecoration(color: widget.isDarkMode ? Colors.grey[800] : Colors.grey[200], borderRadius: BorderRadius.circular(25.0)), child: TabBar(controller: _tabController, indicatorSize: TabBarIndicatorSize.tab, indicator: BoxDecoration(borderRadius: BorderRadius.circular(25.0), color: cardColor, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]), labelColor: Colors.blue, unselectedLabelColor: subTextColor, labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14 * widget.fontScale), tabs: const [Tab(text: "Overview"), Tab(text: "Quick Stats")])),
            const SizedBox(height: 15),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(cardColor, textColor, subTextColor),
                  _buildQuickStatsTab(cardColor, textColor, subTextColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(Color cardColor, Color textColor, Color subTextColor) {
    return SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: _buildBigStatCard("Resolution Rate", "85.5%", "+3.2% from last month", Colors.green, Icons.trending_up, cardColor, textColor)), const SizedBox(width: 15), Expanded(child: _buildBigStatCard("Satisfaction", "4.3", "Based on 245 ratings", Colors.blue, Icons.star, cardColor, textColor))]), const SizedBox(height: 20), Row(children: [Expanded(child: _buildGridCard("153", "Total", const Color(0xFF42A5F5), Icons.folder)), const SizedBox(width: 15), Expanded(child: _buildGridCard("28", "Pending", const Color(0xFFFFA726), Icons.timer))]), const SizedBox(height: 15), Row(children: [Expanded(child: _buildGridCard("75", "Resolved", const Color(0xFF66BB6A), Icons.check_circle)), const SizedBox(width: 15), Expanded(child: _buildGridCard("04", "Urgent", const Color(0xFFEF5350), Icons.warning))]), const SizedBox(height: 30), Text("Top Categories", style: TextStyle(fontSize: 18 * widget.fontScale, fontWeight: FontWeight.bold, color: textColor)), const SizedBox(height: 15), Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)), child: Column(children: [_buildCategoryRow("Academic", "34", 0.8, Colors.blue, textColor, subTextColor), const SizedBox(height: 20), _buildCategoryRow("Facilities", "28", 0.6, Colors.cyan, textColor, subTextColor), const SizedBox(height: 20), _buildCategoryRow("Administration", "19", 0.4, Colors.orange, textColor, subTextColor)])), const SizedBox(height: 30)]));
  }

  Widget _buildQuickStatsTab(Color cardColor, Color textColor, Color subTextColor) {
    return SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: _buildBigStatCard("Resolved Today", "12", "High Efficiency", Colors.green, Icons.check_circle_outline, cardColor, textColor, isSimple: true)), const SizedBox(width: 15), Expanded(child: _buildBigStatCard("Pending", "5", "Needs Attention", Colors.orange, Icons.warning_amber, cardColor, textColor, isSimple: true))]), const SizedBox(height: 25), Text("Live Feed", style: TextStyle(fontSize: 18 * widget.fontScale, fontWeight: FontWeight.bold, color: textColor)), const SizedBox(height: 15), _buildActivityItem(Icons.mark_email_read, Colors.blue, "Email Sent", "Clarification sent for #NUD-1223", "2m ago", cardColor, textColor, subTextColor), _buildActivityItem(Icons.check_circle, Colors.green, "Resolved", "#NUD-1222 closed by Admin", "15m ago", cardColor, textColor, subTextColor), _buildActivityItem(Icons.priority_high, Colors.red, "Urgent", "#NUD-1225 flagged as High", "1h ago", cardColor, textColor, subTextColor), _buildActivityItem(Icons.person_add, Colors.purple, "New User", "Student registered", "3h ago", cardColor, textColor, subTextColor), const SizedBox(height: 30)]));
  }

  Widget _buildBigStatCard(String title, String value, String subtitle, Color color, IconData icon, Color cardColor, Color textColor, {bool isSimple = false}) {
    return Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13 * widget.fontScale, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis, maxLines: 1)), const SizedBox(width: 5), Icon(icon, color: color, size: 20)]), const SizedBox(height: 10), FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(color: textColor, fontSize: 24 * widget.fontScale, fontWeight: FontWeight.bold))), if (!isSimple) ...[const SizedBox(height: 5), Text(subtitle, style: TextStyle(color: color, fontSize: 11 * widget.fontScale, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis)]]));
  }

  Widget _buildGridCard(String count, String label, Color color, IconData icon) {
    return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: Colors.white.withOpacity(0.8), size: 24), const SizedBox(height: 10), FittedBox(fit: BoxFit.scaleDown, child: Text(count, style: TextStyle(color: Colors.white, fontSize: 24 * widget.fontScale, fontWeight: FontWeight.bold))), Text(label, style: TextStyle(color: Colors.white, fontSize: 12 * widget.fontScale))]));
  }

  Widget _buildCategoryRow(String name, String count, double progress, Color color, Color textColor, Color subTextColor) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(name, style: TextStyle(fontWeight: FontWeight.w600, color: textColor, fontSize: 14 * widget.fontScale)), Text(count, style: TextStyle(color: subTextColor, fontSize: 12 * widget.fontScale))]), const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: progress, backgroundColor: color.withOpacity(0.1), valueColor: AlwaysStoppedAnimation<Color>(color), minHeight: 6))]);
  }

  Widget _buildActivityItem(IconData icon, Color color, String badge, String text, String time, Color cardColor, Color textColor, Color subTextColor) {
    return Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)]), child: Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: color, size: 18)), const SizedBox(width: 15), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(badge, style: TextStyle(color: color, fontSize: 11 * widget.fontScale, fontWeight: FontWeight.bold)), Text(text, style: TextStyle(color: textColor, fontSize: 13 * widget.fontScale, fontWeight: FontWeight.w500))])), Text(time, style: TextStyle(color: subTextColor, fontSize: 11 * widget.fontScale))]));
  }
}