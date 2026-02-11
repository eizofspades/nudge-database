import 'package:flutter/material.dart';
import 'summarizer_page.dart';
import 'clarification_email_page.dart'; // NEW IMPORT

class GrievanceDetailsPage extends StatelessWidget {
  final Map<String, String> grievance;

  const GrievanceDetailsPage({super.key, required this.grievance});

  @override
  Widget build(BuildContext context) {
    // Determine Urgency Colors
    Color urgencyBg = grievance['urgency'] == 'High' ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9);
    Color urgencyText = grievance['urgency'] == 'High' ? const Color(0xFFD32F2F) : const Color(0xFF388E3C);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          "Grievance Details",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.blue),
            onPressed: () {},
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 1. PROFILE SECTION
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=11"),
                  backgroundColor: Colors.blue,
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grievance['name']!,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    Text(
                      grievance['category']!,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 2. STUDENT INFO CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  _buildIconTextRow(Icons.person_outline, "20217136"),
                  const SizedBox(height: 10),
                  _buildIconTextRow(Icons.email_outlined, "student@nud.edu.ph"),
                  const SizedBox(height: 10),
                  _buildIconTextRow(Icons.school_outlined, "BS Computer Science"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. COMPLAINT INFO TABLE
            const Text("Complaint Info", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))
                ],
              ),
              child: Column(
                children: [
                  _buildInfoRow("Date Filed", "04/23/2026"),
                  const Divider(height: 30),
                  _buildInfoRow("Category", grievance['category']!),
                  const Divider(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("Urgency", style: TextStyle(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w500)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: urgencyBg, borderRadius: BorderRadius.circular(8)),
                        child: Text(grievance['urgency']!, style: TextStyle(color: urgencyText, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const Divider(height: 30),
                  _buildInfoRow("Short Title", "Grade Miscalculation"),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 4. DOWNLOAD BUTTONS
            _buildDownloadButton(
              context,
              color: const Color(0xFF42A5F5),
              icon: Icons.description,
              label: "Complaint's Report",
              onTap: () => _showComplaintContent(context, grievance['description']!),
            ),
            const SizedBox(height: 15),
            _buildDownloadButton(
              context,
              color: const Color(0xFFFFB74D),
              icon: Icons.assignment,
              label: "NUDSG Report",
              onTap: () {},
            ),

            const SizedBox(height: 40),
            const Divider(),
            const SizedBox(height: 20),

            // 5. ACTIONS HEADER
            const Text("Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),

            // 6. ACTION BUTTONS (Summarize, Clarify, Reject)
            Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                      "Summarize",
                      Colors.blue,
                      Colors.white,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => SummarizerPage(grievance: grievance)));
                      }
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: _buildActionButton(
                        "Clarify",
                        Colors.white,
                        Colors.black,
                        isOutline: true,
                        onTap: () {
                          // Navigate to Clarification Email Page
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ClarificationEmailPage(grievance: grievance)));
                        }
                    )
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: _buildActionButton(
                        "Reject",
                        const Color(0xFFFFEBEE),
                        const Color(0xFFD32F2F),
                        onTap: (){}
                    )
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 7. BOTTOM CONTROLS (Reset, Apply)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.grey,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade300)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Reset"),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Apply", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---

  Widget _buildIconTextRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(width: 12),
        Text(text, style: TextStyle(color: Colors.grey[800], fontSize: 15)),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(color: Colors.grey[900], fontSize: 15, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildDownloadButton(BuildContext context, {required Color color, required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 15),
            const Text("Download", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const Spacer(),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color bg, Color text, {bool isOutline = false, required VoidCallback onTap}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: isOutline ? const BorderSide(color: Colors.grey) : BorderSide.none,
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  void _showComplaintContent(BuildContext context, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(children: [Icon(Icons.subject, color: Colors.blue), SizedBox(width: 10), Text("Complaint Content")]),
          content: Container(
            constraints: const BoxConstraints(maxHeight: 300),
            child: SingleChildScrollView(child: Text(content, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87))),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ],
        );
      },
    );
  }
}