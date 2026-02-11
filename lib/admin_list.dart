import 'package:flutter/material.dart';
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

  // Mock Data
  final List<Map<String, String>> _allGrievances = [
    { "id": "NU-2001", "name": "Espejo, J.", "category": "Academic", "urgency": "High", "status": "In Progress", "description": "Grade miscalculation reported by student. Urgent review requested before course drop deadline." },
    { "id": "NU-2002", "name": "Navarro, R.", "category": "Facilities", "urgency": "Moderate", "status": "Pending", "description": "Air conditioning in Room 404 is leaking water onto student desks." },
    { "id": "NU-2003", "name": "Cruz, A.", "category": "Financial", "urgency": "Low", "status": "Resolved", "description": "Inquiry about lost ID processing time and refund status." },
    { "id": "NU-2004", "name": "Reyes, M.", "category": "Academic", "urgency": "High", "status": "Pending", "description": "Student reports missing lecture materials on the LMS for CS 102." },
    { "id": "NU-2005", "name": "Santos, L.", "category": "Student Life", "urgency": "Low", "status": "Pending", "description": "Request for new sports equipment for the badminton club." },
  ];

  @override
  Widget build(BuildContext context) {
    // Dynamic Colors
    Color bgColor = widget.isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F7FA);
    Color cardColor = widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    Color textColor = widget.isDarkMode ? Colors.white : Colors.black87;
    Color titleColor = widget.isDarkMode ? Colors.white : Colors.blue;
    Color subTextColor = widget.isDarkMode ? Colors.grey[400]! : Colors.grey[700]!;

    // --- FILTERING LOGIC ---
    final filteredList = _allGrievances.where((g) {
      final matchesSearch = g['name']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          g['id']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          g['description']!.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == "All" || g['category'] == _selectedCategory;
      final matchesUrgency = _selectedUrgency == "All" || g['urgency'] == _selectedUrgency;
      final matchesStatus = _selectedStatus == "All" || g['status'] == _selectedStatus;

      return matchesSearch && matchesCategory && matchesUrgency && matchesStatus;
    }).toList();

    return SafeArea(
      child: Container(
        color: bgColor,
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
                  // --- UNIFORM HEADER END ---

                  // --- SEARCH BAR ---
                  TextField(
                    style: const TextStyle(color: Colors.black),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search complaints...',
                      prefixIcon: const Icon(Icons.search, color: Colors.blue),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // --- FILTER BUTTONS ---
                  Row(
                    children: [
                      // "All" Button - Resets Filters
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = "All";
                            _selectedUrgency = "All";
                            _selectedStatus = "All";
                            _searchQuery = "";
                          });
                        },
                        child: _buildTopButton("All", _selectedCategory == "All" && _selectedUrgency == "All"),
                      ),
                      const SizedBox(width: 10),

                      // Category Display Button (Non-clickable just for display or could be quick filter)
                      Expanded(
                          child: _buildTopButton(
                              _selectedCategory == "All" ? "All Categories" : _selectedCategory,
                              false // Always inactive style unless customized
                          )
                      ),
                      const SizedBox(width: 10),

                      // "Filters" Button - Opens Modal
                      GestureDetector(
                          onTap: () => _showFilterModal(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                            decoration: BoxDecoration(
                                color: widget.isDarkMode ? Colors.grey[800] : Colors.grey[200],
                                borderRadius: BorderRadius.circular(12)
                            ),
                            child: Row(
                                children: [
                                  Icon(Icons.tune, size: 18, color: textColor),
                                  const SizedBox(width: 5),
                                  Text(
                                      "Filters",
                                      style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14 * widget.fontScale
                                      )
                                  )
                                ]
                            ),
                          )
                      )
                    ],
                  ),
                ],
              ),
            ),

            // --- LIST VIEW ---
            Expanded(
              child: filteredList.isEmpty
                  ? Center(child: Text("No grievances found", style: TextStyle(color: subTextColor)))
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: filteredList.length,
                itemBuilder: (context, index) {
                  return _buildGrievanceCard(filteredList[index], cardColor, textColor, subTextColor);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildTopButton(String text, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isActive ? Colors.blue : (widget.isDarkMode ? Colors.grey[800] : Colors.grey[200]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
              color: isActive ? Colors.white : (widget.isDarkMode ? Colors.white : Colors.grey[700]),
              fontWeight: FontWeight.bold,
              fontSize: 14 * widget.fontScale
          )
      ),
    );
  }

  Widget _buildGrievanceCard(Map<String, String> grievance, Color cardColor, Color textColor, Color subTextColor) {
    Color badgeColor = grievance['urgency'] == "High" ? const Color(0xFFFFEBEE) : (grievance['urgency'] == "Moderate" ? const Color(0xFFFFF3E0) : const Color(0xFFE8F5E9));
    Color badgeText = grievance['urgency'] == "High" ? const Color(0xFFD32F2F) : (grievance['urgency'] == "Moderate" ? const Color(0xFFF57C00) : const Color(0xFF388E3C));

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
                _actionBtn(Icons.email_outlined, "Email", subTextColor),
                Icon(Icons.more_horiz, color: subTextColor),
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

  // --- FILTER MODAL ---
  void _showFilterModal(BuildContext context) {
    // Temporary variables to hold state inside the modal before applying
    String tempCategory = _selectedCategory;
    String tempUrgency = _selectedUrgency;
    String tempStatus = _selectedStatus;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: widget.isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25.0))),
      builder: (context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              Color modalText = widget.isDarkMode ? Colors.white : Colors.black87;

              return Padding(
                padding: const EdgeInsets.all(25.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)))),
                    const SizedBox(height: 20),
                    Text("Filter Grievances", style: TextStyle(fontSize: 20 * widget.fontScale, fontWeight: FontWeight.bold, color: modalText)),
                    const SizedBox(height: 25),

                    // Category Section
                    _buildFilterSection("Category", ["All", "Academic", "Facilities", "Financial", "Student Life"], tempCategory, (val) => setModalState(() => tempCategory = val), modalText),
                    const SizedBox(height: 20),

                    // Urgency Section
                    _buildFilterSection("Urgency", ["All", "High", "Moderate", "Low"], tempUrgency, (val) => setModalState(() => tempUrgency = val), modalText),
                    const SizedBox(height: 20),

                    // Status Section
                    _buildFilterSection("Status", ["All", "Pending", "In Progress", "Resolved"], tempStatus, (val) => setModalState(() => tempStatus = val), modalText),
                    const SizedBox(height: 30),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                tempCategory = "All";
                                tempUrgency = "All";
                                tempStatus = "All";
                              });
                            },
                            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 15), side: BorderSide(color: Colors.grey[300]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            child: Text("Reset", style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              // Apply filters to main state
                              setState(() {
                                _selectedCategory = tempCategory;
                                _selectedUrgency = tempUrgency;
                                _selectedStatus = tempStatus;
                              });
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            child: const Text("Apply Filters", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            }
        );
      },
    );
  }

  Widget _buildFilterSection(String title, List<String> options, String selectedValue, Function(String) onSelect, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: 16 * widget.fontScale, fontWeight: FontWeight.bold, color: textColor)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: options.map((option) {
            bool isSelected = selectedValue == option;
            return GestureDetector(
              onTap: () => onSelect(option),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue : (widget.isDarkMode ? Colors.grey[800] : Colors.grey[100]),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isSelected ? Colors.blue : Colors.transparent),
                ),
                child: Text(
                  option,
                  style: TextStyle(
                    color: isSelected ? Colors.white : (widget.isDarkMode ? Colors.grey[300] : Colors.grey[600]),
                    fontWeight: FontWeight.bold,
                    fontSize: 12 * widget.fontScale,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}