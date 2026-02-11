import 'package:flutter/material.dart';

class ClarificationEmailPage extends StatelessWidget {
  final Map<String, String> grievance;

  const ClarificationEmailPage({super.key, required this.grievance});

  @override
  Widget build(BuildContext context) {
    // Mock Data based on the passed grievance
    final String recipient = "espejo.j@nud.edu.ph"; // Mock email based on name
    final String subject = "NUDSG Grievance Notification: ${grievance['id']} - ${grievance['category']}";
    final String bodyDefault = "Dear Student,\n\nRegarding your recent grievance filed on 04/23/2026 regarding '${grievance['category']}', we would like to request further clarification on the specific details of the incident.\n\nPlease provide...";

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
          "Clarification Email",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 1. TO FIELD
            const Text("To", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(recipient, style: TextStyle(color: Colors.grey[700], fontSize: 16)),
            ),

            const SizedBox(height: 20),

            // 2. SUBJECT FIELD
            const Text("Subject", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Text(subject, style: TextStyle(color: Colors.grey[700], fontSize: 16)),
            ),

            const SizedBox(height: 20),

            // 3. EMAIL BODY
            const Text("Email Body", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              height: 200,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: TextEditingController(text: bodyDefault),
                maxLines: null,
                decoration: const InputDecoration(border: InputBorder.none),
                style: const TextStyle(height: 1.5, fontSize: 15),
              ),
            ),

            const SizedBox(height: 20),

            // 4. ATTACHMENT INDICATOR (Green Bar)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF66BB6A), // Green
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.mark_email_read, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Complaint's Report", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Spacer(),
                  Text("Attached", style: TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 5. BOTTOM BUTTONS (Preview / Send)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Preview Logic placeholder
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.grey,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade300)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Preview", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Mock Send
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Email Sent Successfully!")));
                      Navigator.pop(context); // Go back
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Send", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}