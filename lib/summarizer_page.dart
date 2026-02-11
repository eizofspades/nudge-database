import 'package:flutter/material.dart';

class SummarizerPage extends StatelessWidget {
  final Map<String, String> grievance;

  const SummarizerPage({super.key, required this.grievance});

  @override
  Widget build(BuildContext context) {
    // Mocking AI Data based on the reference image context
    final String summaryText = "Student ${grievance['name']} reports that the air conditioning unit in Lecture Hall LH3 has been malfunctioning for the past week, causing discomfort during classes and impacting the learning environment.";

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
          "Grievance Summarizer",
          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // --- SECTION 1: ORIGINAL GRIEVANCE ---
                  const Text(
                    "Original Grievance",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB), // Very light grey
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      grievance['description']!,
                      style: const TextStyle(color: Colors.black54, height: 1.5, fontSize: 14),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // --- SECTION 2: SUMMARIZED GRIEVANCE ---
                  // Custom Header with divider lines if desired, or simple text
                  const Text(
                    "Summarized Grievance",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Text(
                      summaryText,
                      style: const TextStyle(color: Colors.black87, height: 1.5, fontSize: 14),
                    ),
                  ),

                  const SizedBox(height: 25),

                  // --- SECTION 3: OFFICER'S RECOMMENDATION ---
                  const Text(
                    "Officer's Recommendation",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4FF), // Light Blue tint
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue.withOpacity(0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Recommendation Item 1 with Badge
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Icon(Icons.circle, size: 8, color: Colors.blue),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "Assign a maintenance request to inspect and repair the AC unit in LH3",
                                style: TextStyle(color: Colors.grey[800], height: 1.4),
                              ),
                            ),
                            const SizedBox(width: 5),
                            // Urgency Chip inside the card
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB74D), // Orange/Yellow
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Text("Low", style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                  Icon(Icons.chevron_right, color: Colors.white, size: 14)
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 15),

                        // Recommendation Item 2
                        _buildBulletPoint("Update ${grievance['name']} and the involved professor on the status of the repair"),
                        const SizedBox(height: 15),

                        // Recommendation Item 3
                        _buildBulletPoint("Monitor the lecture hall for proper temperature regulation"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // --- BOTTOM BUTTONS ---
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Regenerate Logic
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Regenerating Summary...")));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.grey,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade300)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Regenerate", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Approve Logic
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Approved & Saved!")));
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: const Text("Approve & Save", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Icon(Icons.circle, size: 8, color: Colors.blue),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.grey[800], height: 1.4),
          ),
        ),
      ],
    );
  }
}