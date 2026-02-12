import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // --- CONTROLLERS ---
  final _firstNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _studentNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();

  // --- DROPDOWN & AGREEMENT STATE ---
  String? _selectedDept;
  String? _selectedCourse;
  bool _isAgreed = false;
  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;
  bool _isRegistering = false;

  // --- DEPARTMENT & COURSE DATA ---
  final Map<String, List<String>> _deptData = {
    'SASE': [
      'Bachelor in Physical Education',
      'BS Psychology',
      'BA Communication'
    ],
    'SECA': [
      'BS Architecture',
      'BS Computer Engineering',
      'BS Civil Engineering',
      'BS Information Technology with specialization in Mobile and Web Applications',
      'BS Computer Science'
    ],
    'SBMA': [
      'BS Accountancy',
      'BS Hospitality Management',
      'BS Management Accounting',
      'BS Business Administration major in Marketing Management',
      'BS Business Administration major in Financial Management',
      'Human Resource Management',
      'Master in Management',
      'BS Tourism Management'
    ],
  };

  // --- REGISTRATION LOGIC ---
  Future<void> _handleRegister() async {
    // 1. Basic Validations
    if (!_isAgreed) {
      _showSnackBar('Please agree to the Terms and Conditions');
      return;
    }
    if (_selectedDept == null || _selectedCourse == null) {
      _showSnackBar('Please select your Department and Course');
      return;
    }
    if (_passController.text != _confirmPassController.text) {
      _showSnackBar('Passwords do not match');
      return;
    }

    // --- NEW: DOMAIN VALIDATION CHECK ---
    if (!_emailController.text.trim().endsWith('@nu-dasma.edu.ph')) {
      _showSnackBar('Registration Restricted: Only @nu-dasma.edu.ph emails are allowed.');
      return;
    }
    // ------------------------------------

    setState(() => _isRegistering = true);

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      final user = response.user;
      if (user != null) {
        await Supabase.instance.client.from('profiles').upsert({
          'id': user.id,
          'email_address': _emailController.text.trim(),
          'fullname': "${_firstNameController.text.trim()} ${_surnameController.text.trim()}",
          'student_number': _studentNumberController.text.trim(),
          'course': _selectedCourse,
          'department': _selectedDept,
        });

        if (mounted) {
          _showSnackBar('Registration successful! Check your email to verify.', isError: false);
          Navigator.pop(context);
        }
      }
    } catch (e) {
      _showSnackBar(e.toString());
    } finally {
      if (mounted) setState(() => _isRegistering = false);
    }
  }

  // --- TERMS MODAL (UNCUT VERSION) ---
  void _showTermsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                    children: [
                      _buildLegalHeader("Terms and Conditions and User Agreement"),
                      const SizedBox(height: 20),
                      _buildLegalSection("1. Acceptance of Terms", "By accessing or using NUdge, you acknowledge that you have read, understood, and agreed to comply with these Terms and Conditions and this User Agreement. If you do not agree with any part of these terms, you are not authorized to use the platform."),

                      _buildLegalSection("2. Purpose of the Platform", "NUdge is an AI-assisted grievance and feedback platform developed to enhance communication between students of National University Dasmariñas (NU Dasmariñas) and the Student Government (SG).\n\nIt provides a secure, efficient, and confidential digital space for students to:"),
                      _buildBulletPoint("Report grievances or complaints,"),
                      _buildBulletPoint("Provide feedback, and"),
                      _buildBulletPoint("Seek assistance regarding academic and non-academic concerns."),

                      _buildLegalSection("3. User Eligibility", "NUdge is accessible exclusively to: Currently enrolled NU Dasmariñas students, and Authorized Student Government (SG) officers.\n\nTo ensure user authenticity and security, all users must log in using their official NU email address and Student ID. Unauthorized access or impersonation is strictly prohibited."),

                      _buildLegalSection("4. Proper Use of the Platform", "To maintain the integrity and purpose of NUdge, users agree to:\n• Provide accurate, truthful, and verifiable information during registration and submission.\n• Use NUdge solely for legitimate student-related grievances or feedback.\n• Communicate in a respectful, professional, and objective manner."),
                      const SizedBox(height: 10),
                      const Text("Users must not:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      _buildBulletPoint("Submit false, defamatory, or misleading statements."),
                      _buildBulletPoint("Use the platform for personal disputes unrelated to university operations."),
                      _buildBulletPoint("File grievances directly against SG officers (conflict of interest cases should be directed to the Office of Student Affairs or University Ombudsman)."),
                      _buildBulletPoint("Engage in harassment, discrimination, or inappropriate language."),
                      _buildBulletPoint("Attempt to hack, disrupt, or exploit the system."),
                      _buildBulletPoint("Share or distribute confidential or identifying information without consent."),
                      _buildBodyText("Violations of these provisions may result in account suspension, removal of access, or administrative disciplinary actions under NU student policies."),

                      _buildLegalSection("5. Data Privacy, Collection, and Retention", "NUdge strictly adheres to the Data Privacy Act of 2012 (R.A. 10173) and the institutional privacy policies of National University."),
                      _buildSubHeader("Data Collected"),
                      _buildBodyText("The system collects only necessary and relevant information for grievance management, including:"),
                      _buildBulletPoint("Basic user details (Name, NU Email, Student ID)"),
                      _buildBulletPoint("Submitted complaints, uploaded documents, and communication logs"),
                      _buildBulletPoint("System-generated metadata (e.g., timestamps, urgency levels, and case ID)"),

                      _buildSubHeader("Purpose of Collection"),
                      _buildBodyText("Data is collected to:\n• Verify user identity and ensure submission authenticity\n• Enable efficient grievance processing, categorization, and tracking\n• Maintain accountability and transparency in SG grievance handling"),

                      _buildSubHeader("Data Handling and Access"),
                      _buildBodyText("• Data access is restricted to authorized SG officers and designated NU administrators.\n• All information is securely stored in NUdge’s system and processed in compliance with university and legal standards.\n• AI components such as OCR, NLP, and summarization functions process data in encrypted environments and do not share identifiable personal information externally."),

                      _buildSubHeader("Data Retention and Deletion"),
                      _buildBodyText("• Data will be retained for up to three (3) academic years or until the end of a student’s active enrollment, whichever comes first.\n• Records may be anonymized for analytics or research purposes, subject to data privacy safeguards.\n• Users may request data correction, access, or deletion through official NUdge or SG communication channels, consistent with university data retention policies."),

                      _buildLegalSection("6. User Responsibilities and Conduct", "By using NUdge, users acknowledge that they are responsible for the accuracy of the information they submit. Users agree not to misuse or manipulate the grievance process for malicious, personal, or political purposes. Misrepresentation or misuse may result in disciplinary action under the NU Student Code of Conduct."),

                      _buildLegalSection("7. Intellectual Property", "All platform content—including its logo, system design, AI outputs, and documentation—is the intellectual property of NUdge and its development team under Trivictus. Any unauthorized reproduction, modification, or redistribution is strictly prohibited."),

                      _buildLegalSection("8. Limitation of Liability", "While NUdge, its developers, and the NU Dasmariñas Student Government strive for accuracy, reliability, and security, the platform is provided on an “as is” basis. NUdge and its affiliates shall not be liable for:\n• Technical errors, downtime, or data loss,\n• Unauthorized access resulting from user negligence, or\n• Any damages arising from improper or unlawful use of the system."),

                      _buildLegalSection("9. Updates and Modifications", "NUdge reserves the right to update, revise, or modify these Terms and Conditions and User Agreement at any time. Users will be notified of any significant changes through platform announcements or email. Continued use of the system after modifications constitutes acceptance of the updated terms."),

                      _buildLegalSection("10. Contact Information", "For inquiries, assistance, or data-related concerns, you may contact:\nNUdge Development Team – trivictus@gmail.com\nNU Dasmariñas Student Government – nudsg@nu-dasma.ph"),

                      _buildSubHeader("Acknowledgment"),
                      _buildBodyText("By clicking checkbox on the interface or by continuing to use NUdge, you confirm that you have read, understood, and accepted these Terms and Conditions and User Agreement, and consent to the lawful collection, use, and processing of your data in accordance with this policy."),

                      const Divider(height: 60, thickness: 2, color: Color(0xFF1976D2)),

                      _buildLegalHeader("Data Privacy Policy"),
                      _buildLegalSection("1. Overview", "NUdge upholds your right to privacy in compliance with the Data Privacy Act of 2012 (R.A. 10173). This policy explains how we collect, use, protect, and retain your personal information when using the NUdge grievance platform."),

                      _buildLegalSection("2. Information We Collect", "We collect only the necessary information required to verify user identity and process grievances, including:"),
                      _buildBulletPoint("Full Name"),
                      _buildBulletPoint("NU Email and Student ID"),
                      _buildBulletPoint("Submitted grievance or feedback content"),
                      _buildBulletPoint("Uploaded attachments (documents or images)"),
                      _buildBulletPoint("System-generated data such as timestamps, urgency, and category"),

                      _buildLegalSection("3. How We Use Your Information", "Your information is used to:\n• Authenticate your identity and validate your submission\n• Process and categorize grievances efficiently using AI-assisted tools\n• Notify you of case updates, acknowledgements, or resolutions\n• Generate anonymized reports for internal governance improvement"),

                      _buildLegalSection("4. Data Sharing and Access", "• Only authorized SG officers, system administrators, and relevant university offices may access submitted grievances.\n• AI modules perform automated summarization and categorization securely; no personal information is shared with third parties.\n• Data will never be sold, rented, or disclosed for commercial use."),

                      _buildLegalSection("5. Data Storage and Retention", "• Data are stored securely on university-approved servers or encrypted cloud storage.\n• Retention period: up to three (3) academic years, or until resolution and reporting requirements are fulfilled.\n• After the retention period, data will be anonymized or permanently deleted unless legally required to retain records."),

                      _buildLegalSection("6. User Rights", "Under the Data Privacy Act, you have the right to:\n• Access and review your submitted information.\n• Request correction of inaccurate data.\n• Withdraw consent or request deletion of your data, subject to university policy.\n• File a complaint to the NU Data Protection Officer (DPO) or the National Privacy Commission (NPC) for privacy-related concerns."),

                      _buildLegalSection("7. Data Protection Measures", "NUdge employs multiple layers of protection including:\n• Encrypted data transmission (HTTPS / SSL)\n• Role-based access control for authorized users\n• Secure database management and audit trails\n• Regular security assessments and privacy reviews"),

                      _buildLegalSection("8. Updates to the Policy", "NUdge may update this Privacy Policy as needed. Users will be notified of significant changes through system announcements or email."),

                      const SizedBox(height: 30),
                      const Center(child: Text("© 2026 NU Dasmariñas Student Government", style: TextStyle(color: Colors.grey, fontSize: 11))),
                    ],
                  ),
                ),
                // --- STICKY "I ACCEPT" BUTTON ---
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -5))]),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() => _isAgreed = true);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1976D2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: const Text("I Accept", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- UI BUILDING HELPERS ---
  Widget _buildLegalHeader(String t) => Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)));

  Widget _buildLegalSection(String title, String body) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(top: 20, bottom: 5), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
    Text(body, style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black87)),
  ]);

  Widget _buildSubHeader(String t) => Padding(padding: const EdgeInsets.only(top: 15, bottom: 5), child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1976D2))));

  Widget _buildBodyText(String t) => Text(t, style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black87));

  Widget _buildBulletPoint(String t) => Padding(padding: const EdgeInsets.only(left: 15, top: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text("• ", style: TextStyle(fontWeight: FontWeight.bold)),
    Expanded(child: Text(t, style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black87))),
  ]));

  // --- MAIN APP UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF64B5F6), Color(0xFF1976D2)]),
            ),
          ),
          ClipPath(
            clipper: SignupHeaderClipper(),
            child: Container(
              height: 220, color: Colors.white, width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.description_outlined, size: 40, color: Colors.white)),
                  const Text("NUdge", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1976D2))),
                ],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(icon: const Icon(Icons.arrow_back, color: Colors.blue), onPressed: () => Navigator.pop(context)),
                  const SizedBox(height: 130),
                  Row(
                    children: [
                      Expanded(child: _buildFieldColumn("First Name", _firstNameController)),
                      const SizedBox(width: 15),
                      Expanded(child: _buildFieldColumn("Surname", _surnameController)),
                    ],
                  ),
                  _buildLabel("Student Number"),
                  _buildTextField(_studentNumberController),
                  // Updated label to indicate domain restriction
                  _buildLabel("Email Address (@nu-dasma.edu.ph)"),
                  _buildTextField(_emailController),
                  _buildLabel("Department"),
                  _buildDropdown(
                    value: _selectedDept,
                    items: _deptData.keys.toList(),
                    hint: "Select Department",
                    onChanged: (val) {
                      setState(() { _selectedDept = val; _selectedCourse = null; });
                    },
                  ),
                  _buildLabel("Course"),
                  _buildDropdown(
                    value: _selectedCourse,
                    items: _selectedDept == null ? [] : _deptData[_selectedDept]!,
                    hint: _selectedDept == null ? "Select Department first" : "Select Course",
                    onChanged: _selectedDept == null ? null : (val) => setState(() => _selectedCourse = val),
                  ),
                  _buildLabel("Password"),
                  _buildTextField(_passController, isPassword: true, isVisible: _isPasswordVisible, onToggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible)),
                  _buildLabel("Confirm Password"),
                  _buildTextField(_confirmPassController, isPassword: true, isVisible: _isConfirmVisible, onToggle: () => setState(() => _isConfirmVisible = !_isConfirmVisible)),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      onPressed: _isRegistering ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.3), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), side: const BorderSide(color: Colors.white54)),
                      child: _isRegistering ? const CircularProgressIndicator(color: Colors.white) : const Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildTermsRow(),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldColumn(String label, TextEditingController controller) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_buildLabel(label), _buildTextField(controller)]);
  Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 6, left: 5, top: 10), child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)));
  Widget _buildTextField(TextEditingController controller, {bool isPassword = false, bool isVisible = false, VoidCallback? onToggle}) {
    return Container(
      height: 45, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
      child: TextField(
        controller: controller, obscureText: isPassword ? !isVisible : false,
        decoration: InputDecoration(border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          suffixIcon: isPassword ? IconButton(icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey, size: 20), onPressed: onToggle) : null,
        ),
      ),
    );
  }
  Widget _buildDropdown({required String? value, required List<String> items, required String hint, required void Function(String?)? onChanged}) {
    return Container(
      height: 45, padding: const EdgeInsets.symmetric(horizontal: 15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value, isExpanded: true, hint: Text(hint, style: TextStyle(color: Colors.grey[400], fontSize: 13)),
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12, color: Colors.black87)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
  Widget _buildTermsRow() {
    return Row(children: [
      Checkbox(value: _isAgreed, onChanged: (v) => setState(() => _isAgreed = v!), fillColor: WidgetStateProperty.all(Colors.white), checkColor: Colors.blue, side: const BorderSide(color: Colors.white)),
      Expanded(child: GestureDetector(onTap: () => _showTermsModal(context), child: const Text("I agree to the Terms, User Agreement, and Data Privacy Policy", style: TextStyle(color: Colors.white, fontSize: 10, decoration: TextDecoration.underline)))),
    ]);
  }
  void _showSnackBar(String m, {bool isError = true}) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: isError ? Colors.red : Colors.green));
}

class SignupHeaderClipper extends CustomClipper<Path> {
  @override Path getClip(Size size) {
    var path = Path(); path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(size.width / 2, size.height + 40, size.width, size.height - 60);
    path.lineTo(size.width, 0); path.close(); return path;
  }
  @override bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}