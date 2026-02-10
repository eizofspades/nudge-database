import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'my_grievances_page.dart';
import 'notification_service.dart';

class SubmitGrievancePage extends StatefulWidget {
  const SubmitGrievancePage({super.key});

  @override
  State<SubmitGrievancePage> createState() => _SubmitGrievancePageState();
}

class _SubmitGrievancePageState extends State<SubmitGrievancePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _studentNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  String? _selectedCategory;
  String _selectedUrgency = 'Low';
  bool _isCertified = false;
  bool _isSubmitting = false;
  bool _isSavingDraft = false;
  bool _isLoadingProfile = true;

  PlatformFile? _pickedFile;

  final List<String> _categories = ['Academic', 'Facility', 'Finance', 'Student Welfare', 'Others'];

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoadingProfile = false);
      return;
    }

    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (mounted) {
        setState(() {
          if (profile != null) {
            _nameController.text = profile['fullname'] ?? '';
            _studentNumberController.text = profile['student_number'] ?? '';
            _emailController.text = profile['email_address'] ?? user.email ?? '';
          } else {
            _emailController.text = user.email ?? '';
          }
          _isLoadingProfile = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      if (mounted) {
        setState(() {
          _emailController.text = user.email ?? '';
          _isLoadingProfile = false;
        });
      }
    }
  }

  Future<void> _showSaveDraftConfirmation() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Draft"),
        content: const Text("Do you want to save this as a draft? You can complete it later."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _saveDraft();
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDraft() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a Title to save as draft")),
      );
      return;
    }

    setState(() => _isSavingDraft = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw "User not logged in";

      String? fileId;
      if (_pickedFile != null) {
        fileId = DateTime.now().millisecondsSinceEpoch.toString();
        final bytes = _pickedFile!.bytes ?? await File(_pickedFile!.path!).readAsBytes();
        await Supabase.instance.client.storage.from('attachments').uploadBinary(
          fileId,
          bytes,
          fileOptions: FileOptions(contentType: _pickedFile!.extension != null ? 'application/${_pickedFile!.extension}' : null),
        );
      }

      await Supabase.instance.client.from('grievances').insert({
        'user_id': user.id,
        'student_name': _nameController.text.trim(),
        'student_number': _studentNumberController.text.trim(),
        'student_email': _emailController.text.trim(),
        'concern_type': _selectedCategory ?? 'Other',
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'urgency': _selectedUrgency,
        'is_certified': _isCertified,
        'status': 'Draft',
        'attachment_name': _pickedFile?.name,
        'file_id': fileId,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Draft saved successfully!"), backgroundColor: Colors.blue),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingDraft = false);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf', 'docx'],
    );

    if (result != null) {
      final file = result.files.first;
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Confirm Attachment"),
            content: Text("Do you want to attach '${file.name}'?"),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                onPressed: () {
                  setState(() => _pickedFile = file);
                  Navigator.pop(context);
                },
                child: const Text("Confirm"),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _showDownloadConfirmation() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Download"),
        content: const Text("Do you want to download 'Greivance_Report_Template.docx'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _startDownload();
            },
            child: const Text("Download"),
          ),
        ],
      ),
    );
  }

  Future<void> _startDownload() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: const [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(child: Text("Downloading Greivance_Report_Template...")),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    final Uri url = Uri.parse('https://qsflnwpmcnhpungglzpm.supabase.co/storage/v1/object/public/templates/Greivance_Report_Template.docx');

    if (mounted) {
      Navigator.pop(context);
      try {
        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
          throw 'Could not launch download link';
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _submitGrievance() async {
    if (_nameController.text.trim().isEmpty || 
        _studentNumberController.text.trim().isEmpty || 
        _emailController.text.trim().isEmpty ||
        _selectedCategory == null ||
        _titleController.text.trim().isEmpty ||
        _descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill in all required fields")));
      return;
    }

    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Attachment is required!"), backgroundColor: Colors.orange));
      return;
    }

    if (!_isCertified) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please certify the information is true and accurate")));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw "User not logged in";

      // Upload file to Supabase Storage
      final fileId = DateTime.now().millisecondsSinceEpoch.toString();
      final bytes = _pickedFile!.bytes ?? await File(_pickedFile!.path!).readAsBytes();
      
      await Supabase.instance.client.storage.from('attachments').uploadBinary(
        fileId,
        bytes,
        fileOptions: FileOptions(contentType: _pickedFile!.extension != null ? 'application/${_pickedFile!.extension}' : null),
      );

      await Supabase.instance.client.from('grievances').insert({
        'user_id': user.id,
        'student_name': _nameController.text.trim(),
        'student_number': _studentNumberController.text.trim(),
        'student_email': _emailController.text.trim(),
        'concern_type': _selectedCategory,
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'urgency': _selectedUrgency,
        'is_certified': _isCertified,
        'status': 'Pending',
        'attachment_name': _pickedFile?.name,
        'file_id': fileId, // Store the reference to the file in storage
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Grievance Successfully Submitted!"), backgroundColor: Colors.green));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text("Submission Form", style: TextStyle(color: Colors.grey, fontSize: 16)),
        actions: [
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: Supabase.instance.client
                .from('grievances')
                .stream(primaryKey: ['id'])
                .eq('user_id', user?.id ?? ''),
            builder: (context, snapshot) {
              return ListenableBuilder(
                listenable: NotificationService(),
                builder: (context, _) {
                  bool hasUnseen = false;
                  List<String> currentIds = [];
                  if (snapshot.hasData) {
                    currentIds = snapshot.data!.map((g) => g['id'].toString()).toList();
                    hasUnseen = currentIds.any((id) => !NotificationService().seenIds.contains(id));
                  }
                  
                  return Builder(
                    builder: (context) => GestureDetector(
                      onTap: () {
                        NotificationService().markAllAsSeen(currentIds);
                        Scaffold.of(context).openEndDrawer();
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: null, // Handled by GestureDetector
                            icon: const Icon(Icons.notifications_none, color: Colors.blue)
                          ),
                          if (hasUnseen)
                            Positioned(
                              right: 12, 
                              top: 12, 
                              child: Container(
                                width: 8, 
                                height: 8, 
                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)
                              )
                            )
                        ],
                      ),
                    ),
                  );
                }
              );
            },
          )
        ],
      ),
      endDrawer: _buildNotificationDrawer(),
      body: _isLoadingProfile 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Submit a Grievance", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
            const Text("List down all the details below:", style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 25),

            _buildFieldLabel("Name"),
            _buildTextField(_nameController, "Your Full Name", readOnly: true),

            _buildFieldLabel("Student Number"),
            _buildTextField(_studentNumberController, "20XX-XXXXXX"),

            _buildFieldLabel("Email"),
            _buildTextField(_emailController, "Loading Email...", readOnly: true),

            _buildFieldLabel("Type of Concern"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(color: Colors.grey[100], border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text("Select Category", style: TextStyle(color: Colors.grey)),
                  value: _selectedCategory,
                  items: _categories.map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                ),
              ),
            ),
            const SizedBox(height: 15),

            _buildFieldLabel("Short Title"),
            _buildTextField(_titleController, "Eg. Broken Chairs in the Auditorium"),

            _buildFieldLabel("Description"),
            TextField(
              controller: _descController,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: "Please describe who, what, when, where...",
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)),
              ),
            ),
            const SizedBox(height: 20),

            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              _buildFieldLabel("Attachments"),
              const Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 20),
            ]),
            const Text("JPG, PNG, PDF, DOCX *Max 25 MB.", style: TextStyle(color: Colors.grey, fontSize: 10)),
            const SizedBox(height: 10),
            
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10), border: Border.all(color: _pickedFile == null ? Colors.red.shade200 : Colors.grey.shade300)),
              child: Row(children: [
                Icon(_pickedFile == null ? Icons.error_outline : Icons.picture_as_pdf, color: _pickedFile == null ? Colors.red : Colors.grey),
                const SizedBox(width: 10),
                Expanded(child: Text(_pickedFile == null ? "No attachment yet (Required)*" : _pickedFile!.name, style: TextStyle(fontSize: 12, color: _pickedFile == null ? Colors.red : Colors.grey[700]))),
                if (_pickedFile != null) IconButton(onPressed: () => setState(() => _pickedFile = null), icon: const Icon(Icons.close, color: Colors.red, size: 18)),
              ]),
            ),
            const SizedBox(height: 10),
            
            Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _pickFile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _pickedFile == null ? Colors.grey[300] : Colors.green[100],
                    foregroundColor: _pickedFile == null ? Colors.black : Colors.green[800],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: Text(_pickedFile == null ? "Choose File" : "File Chosen ✓", style: const TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _showDownloadConfirmation,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300], foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                  child: const Text("Download Report_Template(.docx)", style: TextStyle(fontSize: 10), textAlign: TextAlign.center),
                ),
              ),
            ]),

            const SizedBox(height: 20),
            _buildFieldLabel("Perceived Urgency"),
            Row(children: [
              _buildUrgencyButton("Low", Colors.green),
              const SizedBox(width: 8),
              _buildUrgencyButton("Medium", Colors.orange),
              const SizedBox(width: 8),
              _buildUrgencyButton("High", Colors.red),
            ]),

            const SizedBox(height: 20),
            Row(children: [
              Checkbox(value: _isCertified, onChanged: (val) => setState(() => _isCertified = val!)),
              const Expanded(child: Text("I certify that the information is true and accurate", style: TextStyle(fontSize: 12, color: Colors.grey))),
            ]),

            const SizedBox(height: 25),
            Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitGrievance,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600], foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  child: _isSubmitting 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                    : const Text("Submit Complaint", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSavingDraft ? null : _showSaveDraftConfirmation,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300], foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                  child: _isSavingDraft
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                    : const Text("Save Draft", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(padding: const EdgeInsets.only(bottom: 8.0), child: RichText(text: TextSpan(text: label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 14), children: const [TextSpan(text: ' *', style: TextStyle(color: Colors.red))])));
  }

  Widget _buildTextField(TextEditingController controller, String hint, {bool readOnly = false}) {
    return Padding(padding: const EdgeInsets.only(bottom: 15.0), child: TextField(controller: controller, readOnly: readOnly, decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.grey, fontSize: 14), filled: true, fillColor: readOnly ? Colors.grey[200] : Colors.grey[100], contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey.shade300)))));
  }

  Widget _buildUrgencyButton(String level, Color color) {
    bool isSelected = _selectedUrgency == level;
    return Expanded(child: GestureDetector(onTap: () => setState(() => _selectedUrgency = level), child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: isSelected ? color.withOpacity(0.1) : Colors.grey[100], border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: 1.5), borderRadius: BorderRadius.circular(10)), child: Center(child: Text(level, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? color : Colors.black54))))));
  }

  Widget _buildNotificationDrawer() {
    final user = Supabase.instance.client.auth.currentUser;
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.85,
      backgroundColor: Colors.white,
      child: ListenableBuilder(
        listenable: NotificationService(),
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Notifications",
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context); // Close drawer
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const MyGrievancesPage()));
                      },
                      child: const Text("View all", style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Supabase.instance.client
                      .from('grievances')
                      .stream(primaryKey: ['id'])
                      .eq('user_id', user?.id ?? '')
                      .order('created_at', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No notifications yet.", style: TextStyle(color: Colors.grey)));

                    final notifications = snapshot.data!;

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        final item = notifications[index];
                        final String id = item['id'].toString();
                        final status = item['status'] ?? 'Pending';
                        final title = item['title'] ?? 'Grievance Update';
                        final createdAt = DateTime.parse(item['created_at']);
                        final timeStr = DateFormat('dd MMM yyyy • hh:mm a').format(createdAt);
                        final bool isRead = NotificationService().readIds.contains(id);
                        
                        String message = "";
                        IconData icon = Icons.info_outline;
                        Color color = Colors.blue;

                        if (status == 'Draft') {
                          message = "You have a saved draft: '$title'";
                          icon = Icons.edit_note;
                          color = Colors.orange;
                        } else if (status == 'Pending') {
                          message = "Your grievance '$title' has been submitted successfully.";
                          icon = Icons.mail_outline;
                        } else if (status == 'In Progress') {
                          message = "Your grievance '$title' is now In Progress.";
                          icon = Icons.description;
                        } else if (status == 'Resolved') {
                          message = "Grievance '$title' has been marked as Resolved.";
                          icon = Icons.assignment_turned_in;
                          color = Colors.green;
                        } else {
                          message = "Update on grievance '$title': Status is $status.";
                        }

                        return _buildNotificationItem(
                          icon: icon,
                          color: color,
                          title: message,
                          time: timeStr,
                          isRead: isRead,
                          onTap: () {
                            NotificationService().markAsRead(id);
                            Navigator.pop(context); // Close drawer
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const MyGrievancesPage()));
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        }
      ),
    );
  }

  Widget _buildNotificationItem({required IconData icon, required Color color, required String title, required String time, required bool isRead, required VoidCallback onTap}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            color: isRead ? Colors.transparent : Colors.grey.withOpacity(0.15),
            padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13, 
                          fontWeight: isRead ? FontWeight.w500 : FontWeight.bold, 
                          color: Colors.black87
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 11, 
                          color: isRead ? Colors.grey[500] : Colors.grey[700]
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
