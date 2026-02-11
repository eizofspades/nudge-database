import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme_service.dart';
import 'main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoading = true;
  Map<String, dynamic>? _profileData;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  /// Fetches the user profile automatically from Supabase
  Future<void> _fetchUserProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      // This selects all columns, including your new first_name and last_name
      final data = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _profileData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Helper to show Success/Error dialogs
  void _showStatusDialog(String title, String message, bool isError) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline,
                color: isError ? Colors.red : Colors.green),
            const SizedBox(width: 10),
            Text(title, style: TextStyle(color: isError ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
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

  /// Handles Password Reset Logic
  Future<void> _showChangePasswordDialog() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    final email = _profileData?['email_address'] ?? user.email ?? "";

    final TextEditingController otpController = TextEditingController();
    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController confirmPasswordController = TextEditingController();

    bool isCodeSent = false;
    bool isResetLoading = false;
    bool isNewPasswordVisible = false;
    bool isConfirmPasswordVisible = false;

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(isCodeSent ? "Verify & Change" : "Change Password"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isCodeSent) ...[
                      Text("We will send a verification code to $email."),
                      const SizedBox(height: 15),
                    ] else ...[
                      const Text("Enter the code sent to your email and your new password."),
                      const SizedBox(height: 15),
                      TextField(
                        controller: otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "6-Digit Code",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: newPasswordController,
                        obscureText: !isNewPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(isNewPasswordVisible ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setDialogState(() => isNewPasswordVisible = !isNewPasswordVisible),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: confirmPasswordController,
                        obscureText: !isConfirmPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "Confirm Password",
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off),
                            onPressed: () => setDialogState(() => isConfirmPasswordVisible = !isConfirmPasswordVisible),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isResetLoading ? null : () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: isResetLoading ? null : () async {
                    setDialogState(() => isResetLoading = true);
                    try {
                      if (!isCodeSent) {
                        await Supabase.instance.client.auth.resetPasswordForEmail(email);
                        setDialogState(() => isCodeSent = true);
                      } else {
                        final otp = otpController.text.trim();
                        final newPassword = newPasswordController.text.trim();
                        final confirmPassword = confirmPasswordController.text.trim();

                        if (otp.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) throw "Fill in all fields";
                        if (newPassword != confirmPassword) throw "Passwords do not match";

                        await Supabase.instance.client.auth.verifyOTP(token: otp, type: OtpType.recovery, email: email);
                        await Supabase.instance.client.auth.updateUser(UserAttributes(password: newPassword));

                        if (mounted) {
                          Navigator.pop(context);
                          _showStatusDialog("Success", "Password changed successfully!", false);
                        }
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
                    } finally {
                      setDialogState(() => isResetLoading = false);
                    }
                  },
                  child: isResetLoading
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(isCodeSent ? "Update Password" : "Send Code"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = ThemeService().primaryColor;
    final isWhiteTheme = primaryColor == const Color(0xFFFFFFFF);
    final cardColor = isWhiteTheme ? const Color(0xFF42A5F5) : primaryColor;
    final titleColor = const Color(0xFF1565C0);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // --- MAPPING DATABASE COLUMNS TO VARIABLES ---
    final firstName = _profileData?['first_name'] ?? "";
    final lastName = _profileData?['last_name'] ?? "";
    final fullName = (firstName.isEmpty && lastName.isEmpty)
        ? "N/A"
        : "$firstName $lastName".trim();

    final email = _profileData?['email_address'] ?? "N/A";
    final course = _profileData?['course'] ?? "N/A";
    final department = _profileData?['department'] ?? "N/A";
    final studentNumber = _profileData?['student_number'] ?? "N/A";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1565C0)),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const StudentDashboard()),
                  (route) => false,
            );
          },
        ),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                "My Profile",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: titleColor),
              ),
              const Text(
                "Personal Information",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 30),

              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [cardColor, cardColor.withOpacity(0.9)],
                    ),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: cardColor.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info, color: Colors.white, size: 22),
                            SizedBox(width: 8),
                            Text(
                                "Basic Information",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),

                        _buildInfoTile("Full Name", fullName),
                        const SizedBox(height: 15),

                        _buildInfoTile("Email Address", email),
                        const SizedBox(height: 15),

                        _buildInfoTile("Course", course),
                        const SizedBox(height: 15),

                        _buildInfoTile("Department", department),
                        const SizedBox(height: 15),

                        _buildInfoTile("Student ID", studentNumber),
                        const SizedBox(height: 15),

                        _buildActionTile(
                          label: "Password",
                          value: "Change Password",
                          onTap: _showChangePasswordDialog,
                          isLink: true,
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds a standard information row
  Widget _buildInfoTile(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds an actionable row (like the password change link)
  Widget _buildActionTile({
    required String label,
    required String value,
    required VoidCallback onTap,
    bool isLink = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          GestureDetector(
            onTap: onTap,
            child: Text(
              value,
              style: TextStyle(
                color: isLink ? const Color(0xFF42A5F5) : Colors.black87,
                fontWeight: isLink ? FontWeight.bold : FontWeight.w500,
                fontSize: 14,
                decoration: isLink ? TextDecoration.underline : TextDecoration.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}