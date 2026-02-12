import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminStatsTab extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminStatsTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  State<AdminStatsTab> createState() => _AdminStatsTabState();
}

class _AdminStatsTabState extends State<AdminStatsTab> {
  @override
  Widget build(BuildContext context) {
    // Dynamic UI Colors based on theme
    Color bgColor = widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    Color cardColor = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    Color titleColor = widget.isDarkMode ? Colors.white : Colors.blue;
    Color subTextColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey[600]!;

    return Container(
      color: bgColor,
      child: SafeArea(
        child: StreamBuilder<List<Map<String, dynamic>>>(
          // Real-time listener for the grievances table
          stream: Supabase.instance.client.from('grievances').stream(primaryKey: ['id']),
          builder: (context, snapshot) {
            // Calculation placeholders
            int total = 0;
            int pending = 0;
            int resolved = 0;
            int urgent = 0;

            Map<String, int> categoryMap = {
              'Academic': 0,
              'Facilities': 0,
              'Finance': 0,
              'Student Welfare': 0,
              'Others': 0
            };

            if (snapshot.hasData && snapshot.data != null) {
              final data = snapshot.data!;
              total = data.length;
              pending = data.where((g) => g['status'] == 'Pending').length;
              resolved = data.where((g) => g['status'] == 'Resolved').length;
              urgent = data.where((g) => g['urgency'] == 'High').length;

              // Tally categories based on concern_type
              for (var g in data) {
                String type = g['concern_type'] ?? 'Others';
                if (categoryMap.containsKey(type)) {
                  categoryMap[type] = categoryMap[type]! + 1;
                } else {
                  categoryMap['Others'] = categoryMap['Others']! + 1;
                }
              }
            }

            return Column(
              children: [
                // Simplified Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(25, 20, 25, 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.bar_chart_rounded, color: Colors.blue, size: 32 * widget.fontScale),
                      Text(
                        "Overview Statistics",
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 24 * widget.fontScale,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.notifications_none, color: Colors.blue, size: 28 * widget.fontScale),
                    ],
                  ),
                ),

                // Main Content Area
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      // Status Grid - Larger and taking more vertical space
                      Row(
                        children: [
                          Expanded(child: _buildGridCard(total.toString(), "Total Grievances", const Color(0xFF42A5F5), Icons.folder_rounded)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildGridCard(pending.toString(), "Pending Review", const Color(0xFFFFA726), Icons.hourglass_top_rounded)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(child: _buildGridCard(resolved.toString(), "Resolved Cases", const Color(0xFF66BB6A), Icons.task_alt_rounded)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildGridCard(urgent.toString().padLeft(2, '0'), "Urgent Priority", const Color(0xFFEF5350), Icons.emergency_rounded)),
                        ],
                      ),
                      const SizedBox(height: 35),

                      // Category Performance Section
                      Padding(
                        padding: const EdgeInsets.only(left: 5, bottom: 15),
                        child: Text(
                          "Departmental Breakdown",
                          style: TextStyle(
                              fontSize: 20 * widget.fontScale,
                              fontWeight: FontWeight.bold,
                              color: textColor
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8)
                              )
                            ]
                        ),
                        child: Column(
                          children: categoryMap.entries.map((entry) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 25.0),
                              child: _buildCategoryRow(
                                  entry.key,
                                  entry.value.toString(),
                                  (entry.value / (total > 0 ? total : 1)),
                                  _getCategoryColor(entry.key),
                                  textColor,
                                  subTextColor
                              ),
                            );
                          }).toList()..removeLast(), // Remove extra padding from the last item
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildGridCard(String count, String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 32),
          const SizedBox(height: 15),
          Text(count, style: TextStyle(color: Colors.white, fontSize: 32 * widget.fontScale, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14 * widget.fontScale, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(String name, String count, double progress, Color color, Color textColor, Color subTextColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontWeight: FontWeight.w700, color: textColor, fontSize: 15 * widget.fontScale)),
              Text("$count Reports", style: TextStyle(color: subTextColor, fontSize: 13 * widget.fontScale, fontWeight: FontWeight.w500))
            ]
        ),
        const SizedBox(height: 12),
        ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
                value: progress.isNaN ? 0.0 : progress,
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 10
            )
        ),
      ],
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Academic': return Colors.blue;
      case 'Facilities': return Colors.cyan;
      case 'Finance': return Colors.green;
      case 'Student Welfare': return Colors.purple;
      default: return Colors.orange;
    }
  }
}