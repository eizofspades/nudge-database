import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
gimport 'main.dart';

class MyGrievancesPage extends StatefulWidget {
  const MyGrievancesPage({super.key});

  @override
  State<MyGrievancesPage> createState() => _MyGrievancesPageState();
}

class _MyGrievancesPageState extends State<MyGrievancesPage> {
  bool _showDrafts = false;
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _userProfile = data;
        });
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    }
  }

  void _showDownloadError(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text("Download Error", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _calculateYear(String? studentNumber) {
    if (studentNumber == null || studentNumber.length < 4) return "N/A";
    
    try {
      int entryYear = int.parse(studentNumber.substring(0, 4));
      DateTime now = DateTime.now();
      int currentYear = now.year;
      int currentMonth = now.month;

      int yearLevel = currentYear - entryYear;
      if (currentMonth >= 8) {
        yearLevel += 1;
      }

      if (yearLevel <= 0) return "1st Year";
      if (yearLevel == 1) return "1st Year";
      if (yearLevel == 2) return "2nd Year";
      if (yearLevel == 3) return "3rd Year";
      return "${yearLevel}th Year";
    } catch (e) {
      return "N/A";
    }
  }

  Future<void> _handleDownload(String fileName, String? fileId, String bucket) async {
    if (fileId == null || fileId.isEmpty) {
      _showDownloadError("No file associated with this grievance.");
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Download"),
        content: Text("Do you want to download '$fileName'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Confirm")),
        ],
      ),
    );

    if (confirm != true) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(child: Text("Downloading $fileName...")),
          ],
        ),
      ),
    );

    try {
      final String signedUrl = await Supabase.instance.client.storage
          .from(bucket)
          .createSignedUrl(fileId, 60);

      final Uri url = Uri.parse(signedUrl);

      if (mounted) Navigator.pop(context);

      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch download link';
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        _showDownloadError("Download failed. Please check your connection.");
      }
    }
  }

  void _viewGrievanceDetails(Map<String, dynamic> data) {
    final dept = _userProfile?['department'] ?? "N/A";
    final year = _calculateYear(data['student_number']);
    final attachmentName = data['attachment_name'] ?? 'Complaint_Report.file';
    final fileId = data['file_id']; 
    final grievanceId = "#NU-${data['id'].toString().substring(0, 4).toUpperCase()}";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: ListView(
            controller: controller,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                children: [
                  const Text(
                    "Grievance Details –",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                  ),
                  Text(
                    grievanceId,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E88E5)),
                  ),
                ],
              ),
              const SizedBox(height: 25),

              _buildSectionTitle("Student Info"),
              _buildDetailCard([
                _buildDetailRow("Name:", data['student_name'] ?? 'N/A'),
                _buildDetailRow("Student Number:", data['student_number'] ?? 'N/A'),
                _buildDetailRow("Email:", data['student_email'] ?? 'N/A'),
                _buildDetailRow("Department:", dept),
                _buildDetailRow("Year:", year),
              ]),

              const SizedBox(height: 25),
              _buildSectionTitle("Complaint Info"),
              _buildDetailCard([
                _buildDetailRow("Date Filed:", data['created_at'] != null ? DateFormat('MM-DD-YYYY').format(DateTime.parse(data['created_at'])) : 'MM-DD-YYYY'),
                _buildDetailRow("Category:", data['concern_type'] ?? 'Type of Concern', italic: true),
                _buildDetailRow("Urgency:", data['urgency'] ?? 'Level of Urgency', italic: true),
                _buildDetailRow("Short Title:", data['title'] ?? 'Overview Title', quoted: true),
              ]),

              const SizedBox(height: 25),
              _buildSectionTitle("Full Description:"),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))],
                ),
                child: Text(
                  data['description'] ?? 'Lorem ipsum dolor sit amet...',
                  style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.5),
                ),
              ),

              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle("Attachments"),
                  const Text("View all", style: TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.underline)),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      "Download\nComplaint's Report",
                      const Color(0xFF689F38),
                      () => _handleDownload(attachmentName, fileId, 'attachments'),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildActionButton(
                      "Download\nNUDSG Report",
                      const Color(0xFFFBC02D),
                      () => _handleDownload("NUDSG_Report.pdf", "NUDSG_Report_${data['id']}", 'reports'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),
              _buildSectionTitle("Status Log"),
              _buildDetailCard([
                _buildStatusLogRow("Resolved", "MM/DD/YYYY", "00:00 ##"),
                const Divider(height: 1),
                _buildStatusLogRow("Sent to Concerned Office", "MM/DD/YYYY", "00:00 ##"),
                const Divider(height: 1),
                _buildStatusLogRow("Reviewed", "MM/DD/YYYY", "00:00 ##"),
                const SizedBox(height: 5),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text("View all", style: TextStyle(fontSize: 11, color: Colors.grey, decoration: TextDecoration.underline)),
                ),
              ]),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10.0),
    child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black)),
  );

  Widget _buildDetailCard(List<Widget> children) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: Column(children: children),
  );

  Widget _buildDetailRow(String label, String value, {bool italic = false, bool quoted = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 10.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.black)),
        Expanded(
          child: Text(
            quoted ? '"$value"' : value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black87,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildActionButton(String label, Color color, VoidCallback onTap) => ElevatedButton(
    onPressed: onTap,
    style: ElevatedButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 0,
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
    ),
  );

  Widget _buildStatusLogRow(String status, String date, String time) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(status, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.black)),
        Text("$date      $time", style: const TextStyle(fontSize: 11, color: Colors.black87)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Grievances", style: TextStyle(color: Colors.grey, fontSize: 16)),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15.0),
            child: buildGlobalNotificationIcon(context),
          )
        ],
      ),
      endDrawer: buildGlobalNotificationDrawer(context),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const NetworkImage('https://qsflnwpmcnhpungglzpm.supabase.co/storage/v1/object/public/assets/grid_pattern.png'),
            repeat: ImageRepeat.repeat,
            colorFilter: ColorFilter.mode(Colors.white.withOpacity(0.95), BlendMode.screen),
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "My Grievances",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                        ),
                        const Text(
                          "View, track, or clarify submitted grievances",
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 20),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F7),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: StreamBuilder<List<Map<String, dynamic>>>(
                            stream: Supabase.instance.client
                                .from('grievances')
                                .stream(primaryKey: ['id'])
                                .eq('user_id', Supabase.instance.client.auth.currentUser?.id ?? '')
                                .order('created_at', ascending: false),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                              if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No grievances found.", style: TextStyle(color: Colors.grey)));

                              final filteredData = snapshot.data!.where((item) => _showDrafts ? item['status'] == 'Draft' : item['status'] != 'Draft').toList();
                              if (filteredData.isEmpty) return Center(child: Text(_showDrafts ? "No drafts found." : "No submitted grievances found.", style: const TextStyle(color: Colors.grey)));

                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: filteredData.length,
                                itemBuilder: (context, index) {
                                  final item = filteredData[index];
                                  return _buildGrievanceCard(
                                    data: item,
                                    id: "NU-${item['id'].toString().substring(0, 4).toUpperCase()}",
                                    date: item['created_at'] != null ? DateFormat('MM/dd/yyyy').format(DateTime.parse(item['created_at'])) : "N/A",
                                    category: item['concern_type'] ?? 'General',
                                    urgency: item['urgency'] ?? 'Low',
                                    status: item['status'] ?? 'Pending',
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 80), // Extra space to scroll past the floating button
                      ],
                    ),
                  ),
                  Positioned(
                    right: 20,
                    bottom: 20,
                    child: ElevatedButton(
                      onPressed: () => setState(() => _showDrafts = !_showDrafts),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE0E0E0),
                        foregroundColor: Colors.black54,
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      child: Text(
                        _showDrafts ? "See Submitted" : "See Drafts",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildBottomNav(),
          ],
        ),
      ),
    );
  }

  Widget _buildGrievanceCard({required Map<String, dynamic> data, required String id, required String date, required String category, required String urgency, required String status}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Grievance ID: #$id",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1565C0)),
              ),
              const SizedBox(height: 10),
              _buildInfoRow("Date:", date),
              _buildInfoRow("Category:", category),
              Row(
                children: [
                  const SizedBox(width: 80, child: Text("Urgency:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  _buildUrgencyBadge(urgency),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _buildActionLink("View", () => _viewGrievanceDetails(data)),
                  const SizedBox(width: 10),
                  _buildActionLink("Clarify", () {}),
                  const SizedBox(width: 10),
                  _buildActionLink("Appeal", () {}),
                  const SizedBox(width: 10),
                  _buildActionLink("Download", () => _handleDownload(data['attachment_name'] ?? 'Report', data['file_id'], 'attachments')),
                ],
              )
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text("Status:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                _buildStatusBadge(status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Text(value, style: const TextStyle(fontSize: 13, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case "Resolved":
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2E7D32);
        break;
      case "Pending":
        bgColor = const Color(0xFFF3E5F5);
        textColor = const Color(0xFF7B1FA2);
        break;
      case "In Progress":
        bgColor = const Color(0xFFFFF3E0);
        textColor = const Color(0xFFEF6C00);
        break;
      default:
        bgColor = Colors.grey[100]!;
        textColor = Colors.black;
    }

    return Container(
      width: 90,
      height: 45,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
      child: Center(
        child: Text(status, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }

  Widget _buildUrgencyBadge(String urgency) {
    Color bgColor;
    Color textColor;

    if (urgency == "High") {
      bgColor = const Color(0xFFFFEBEE);
      textColor = const Color(0xFFC62828);
    } else {
      bgColor = const Color(0xFFFFFDE7);
      textColor = const Color(0xFFFBC02D);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(5)),
      child: Text(urgency, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _buildActionLink(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(text, style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.w500, decoration: TextDecoration.underline)),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, "Home"),
          _buildNavItem(Icons.brush_outlined, "Theme"),
          _buildNavItem(Icons.person_outline, "Profile"),
          _buildNavItem(Icons.logout, "Log Out"),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.grey, size: 24),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }
}
