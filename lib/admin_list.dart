import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'grievance_details.dart';

class AdminListTab extends StatefulWidget {
  final bool isDarkMode;
  final double fontScale;

  const AdminListTab({super.key, required this.isDarkMode, required this.fontScale});

  @override
  State<AdminListTab> createState() => _AdminListTabState();
}

class _AdminListTabState extends State<AdminListTab> {
  // --- STATE VARIABLES ---
  String _searchQuery = "";
  String _selectedCategory = "All";
  String _selectedUrgency = "All";
  String _selectedStatus = "All";

  @override
  Widget build(BuildContext context) {
    // Dynamic Colors
    Color bgColor = widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    Color cardColor = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    Color titleColor = widget.isDarkMode ? Colors.white : Colors.blue;
    Color subTextColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey[700]!;

    return SafeArea(
      child: Container(
        color: bgColor,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  // --- HEADER ---
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(Icons.assignment, color: Colors.blue, size: 28),
                        ),
                      ),
                      Text(
                        "Grievances",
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

                  // --- SEARCH BAR ---
                  TextField(
                    style: TextStyle(color: textColor),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search complaints...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- FILTER BUTTONS ---
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip("All", _selectedCategory == "All", () => setState(() => _selectedCategory = "All")),
                        const SizedBox(width: 8),
                        _buildFilterChip("Academic", _selectedCategory == "Academic", () => setState(() => _selectedCategory = "Academic")),
                        const SizedBox(width: 8),
                        _buildFilterChip("Facility", _selectedCategory == "Facility", () => setState(() => _selectedCategory = "Facility")),
                        const SizedBox(width: 8),
                        _buildFilterChip("Finance", _selectedCategory == "Finance", () => setState(() => _selectedCategory = "Finance")),
                        const SizedBox(width: 8),
                        _buildFilterChip("Student Welfare", _selectedCategory == "Student Welfare", () => setState(() => _selectedCategory = "Student Welfare")),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // --- REAL-TIME DATABASE LIST ---
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                // Fetch ALL grievances ordered by newest first
                stream: Supabase.instance.client
                    .from('grievances')
                    .stream(primaryKey: ['id'])
                    .order('created_at', ascending: false),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("No grievances found", style: TextStyle(color: subTextColor)));
                  }

                  final data = snapshot.data!;

                  // --- APPLY LOCAL FILTERS ---
                  final filteredList = data.where((g) {
                    final name = (g['student_name'] ?? '').toString().toLowerCase();
                    final id = (g['id'] ?? '').toString().toLowerCase();
                    final desc = (g['description'] ?? '').toString().toLowerCase();
                    final category = (g['concern_type'] ?? 'Other').toString();
                    final urgency = (g['urgency'] ?? 'Low').toString();
                    final status = (g['status'] ?? 'Pending').toString();

                    final matchesSearch = name.contains(_searchQuery.toLowerCase()) ||
                        id.contains(_searchQuery.toLowerCase()) ||
                        desc.contains(_searchQuery.toLowerCase());

                    final matchesCategory = _selectedCategory == "All" || category == _selectedCategory;
                    final matchesUrgency = _selectedUrgency == "All" || urgency == _selectedUrgency;
                    final matchesStatus = _selectedStatus == "All" || status == _selectedStatus;

                    return matchesSearch && matchesCategory && matchesUrgency && matchesStatus;
                  }).toList();

                  if (filteredList.isEmpty) {
                    return Center(child: Text("No results match your filters", style: TextStyle(color: subTextColor)));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final item = filteredList[index];
                      // Format ID to look like "NU-1A2B" (first 4 chars of UUID)
                      final rawId = item['id'].toString();
                      final shortId = "NU-${rawId.length >= 4 ? rawId.substring(0, 4).toUpperCase() : rawId}";

                      // Convert DB map to String map for UI compatibility
                      final Map<String, String> uiData = {
                        "id": shortId,
                        "name": item['student_name'] ?? 'Unknown',
                        "category": item['concern_type'] ?? 'General',
                        "urgency": item['urgency'] ?? 'Low',
                        "status": item['status'] ?? 'Pending',
                        "description": item['description'] ?? '',
                      };

                      return _buildGrievanceCard(uiData, cardColor, textColor, subTextColor);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : (widget.isDarkMode ? Colors.grey[800] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : (widget.isDarkMode ? Colors.grey[300] : Colors.grey[700]),
            fontWeight: FontWeight.bold,
            fontSize: 12 * widget.fontScale,
          ),
        ),
      ),
    );
  }

  Widget _buildGrievanceCard(Map<String, String> grievance, Color cardColor, Color textColor, Color subTextColor) {
    Color badgeColor = grievance['urgency'] == "High" ? const Color(0xFFFFEBEE) : (grievance['urgency'] == "Medium" ? const Color(0xFFFFF3E0) : const Color(0xFFE8F5E9));
    Color badgeText = grievance['urgency'] == "High" ? const Color(0xFFD32F2F) : (grievance['urgency'] == "Medium" ? const Color(0xFFF57C00) : const Color(0xFF388E3C));

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => GrievanceDetailsPage(grievance: grievance)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(grievance['id']!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16 * widget.fontScale, color: Colors.blue)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(12)),
                  child: Text(grievance['urgency']!, style: TextStyle(color: badgeText, fontWeight: FontWeight.bold, fontSize: 12 * widget.fontScale)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(grievance['name']!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18 * widget.fontScale, color: textColor)),
            Text(grievance['category']!, style: TextStyle(color: subTextColor, fontSize: 14 * widget.fontScale)),
            const SizedBox(height: 12),
            Text(
              grievance['description']!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: subTextColor, height: 1.4, fontSize: 14 * widget.fontScale),
            ),
            const SizedBox(height: 15),
            Divider(color: Colors.grey[300]),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _actionBtn(Icons.visibility_outlined, "View", Colors.blue),
                Text(grievance['status']!, style: TextStyle(color: subTextColor, fontSize: 12 * widget.fontScale, fontStyle: FontStyle.italic)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color) {
    return Row(children: [Icon(icon, size: 18, color: color), const SizedBox(width: 5), Text(label, style: TextStyle(color: color, fontSize: 14 * widget.fontScale))]);
  }
}