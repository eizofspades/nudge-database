import 'package:flutter/material.dart';

class FaqPage extends StatefulWidget {
  const FaqPage({super.key});

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  // Search Controller
  final TextEditingController _searchController = TextEditingController();

  // The Data: Questions and Answers
  final List<Map<String, String>> _faqs = [
    {
      "question": "Why is NUdge beneficial?",
      "answer": "NUdge brings all student concerns into one organized, AI-powered platform – no more scattered Google Forms or spreadsheets. It automatically categorizes, summarizes, and prioritizes complaints, helping the Student Government respond faster and more fairly."
    },
    {
      "question": "Who can use NUdge?",
      "answer": "All bonafide students of National University Dasmariñas can use NUdge by logging in with their official university email address."
    },
    {
      "question": "Will my identity be kept private when I submit a grievance?",
      "answer": "Yes. Your identity is kept confidential and is only visible to the authorized Student Government officers handling your specific case."
    },
    {
      "question": "Who manages and reviews the reports submitted on NUdge?",
      "answer": "The NU Dasmariñas Student Government (NUDSG) officers and the specific committees relevant to your concern (e.g., Academics, Facilities) manage the reports."
    },
    {
      "question": "Can I edit or withdraw my submitted concern?",
      "answer": "Currently, submitted concerns cannot be edited to preserve the integrity of the report. However, you may contact the SG if you wish to withdraw a specific grievance."
    },
    {
      "question": "How do I track the status of my concern?",
      "answer": "You can go to the 'My Grievances' section of the app. The status (Pending, In Progress, Resolved) will be updated in real-time."
    },
    {
      "question": "Will I be notified when my concern is resolved?",
      "answer": "Yes! You will receive a notification in the app and an email update once your concern has been marked as Resolved."
    },
  ];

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
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined, color: Colors.blue))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 1. HEADER WITH GHOST TEXT
            SizedBox(
              height: 100, // Fixed height to contain the stack
              width: double.infinity,
              child: Stack(
                children: [
                  // The Ghost "Help" Text (Background)
                  const Positioned(
                    top: 0,
                    right: 60, // Positioned slightly to the right like the wireframe
                    child: Text(
                      "",
                      style: TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF5F5F5), // Very light grey (Ghost effect)
                      ),
                    ),
                  ),

                  // The Main Title (Foreground)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Need Help?",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1565C0), // NU Blue
                          ),
                        ),
                        Text(
                          "Frequency asked questions below",
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 2. SEARCH BAR
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search",
                prefixIcon: const Icon(Icons.search, color: Colors.blue),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),

            const SizedBox(height: 20),

            // 3. EXPANDABLE FAQ LIST
            Expanded(
              child: ListView.builder(
                itemCount: _faqs.length,
                itemBuilder: (context, index) {
                  return _buildFaqCard(_faqs[index]);
                },
              ),
            ),

            // 4. FOOTER "Still need help?"
            Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Still need help? ", style: TextStyle(color: Colors.grey)),
                  GestureDetector(
                    onTap: () {
                      // Logic for Contact Us
                    },
                    child: const Row(
                      children: [
                        Text("Contact us ", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                        Icon(Icons.help_outline, size: 16, color: Colors.grey),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Custom Widget for the Blue Expandable Card
  Widget _buildFaqCard(Map<String, String> faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF42A5F5), // Lighter Blue
            Color(0xFF1976D2), // Darker Blue
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        // Overriding the default expansion tile colors to be transparent
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: Colors.white,
          iconColor: Colors.white,
          title: Text(
            faq["question"]!,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue[800]?.withOpacity(0.3), // Slightly darker inside
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(15),
                  bottomRight: Radius.circular(15),
                ),
              ),
              child: Text(
                faq["answer"]!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.4, // Good line spacing for reading
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}