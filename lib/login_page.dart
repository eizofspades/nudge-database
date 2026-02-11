import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'main.dart'; // Imports StudentDashboard
import 'signup_page.dart';
import 'theme_service.dart';
import 'admin_dashboard.dart'; // Imports AdminDashboard

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // 1. Controllers & State
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isAdmin = false; // Toggle state
  bool _isPasswordVisible = false;

  // 2. UPDATED SIGN IN LOGIC
  Future<void> _handleSignIn() async {
    // ADMIN BYPASS: If the Admin toggle is active, go straight to dashboard
    if (_isAdmin) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboard()),
        );
      }
      return;
    }

    // STUDENT LOGIC: Standard credentials required
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showSnackBar('Please enter email and password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Authenticate with Supabase
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // Load specific theme
      await ThemeService().loadUserTheme();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const StudentDashboard()),
        );
      }
    } on AuthException catch (e) {
      _showSnackBar(e.message == 'Invalid login credentials' ? 'Wrong password' : e.message, isError: true);
    } catch (e) {
      _showSnackBar('Error: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 3. FORGOT PASSWORD LOGIC
  Future<void> _showForgotPasswordDialog() async {
    final TextEditingController resetEmailController = TextEditingController(text: _emailController.text);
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
              title: Text(isCodeSent ? "Verify & Reset" : "Forgot Password"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isCodeSent) ...[
                      const Text("Enter your email to receive a verification code."),
                      const SizedBox(height: 15),
                      TextField(
                        controller: resetEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: "Email Address", border: OutlineInputBorder()),
                      ),
                    ] else ...[
                      const Text("Enter the code sent to your email and your new password."),
                      const SizedBox(height: 15),
                      TextField(
                        controller: otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "6-Digit Code", border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 10),
                      _buildDialogTextField(newPasswordController, "New Password", isNewPasswordVisible,
                              (val) => setDialogState(() => isNewPasswordVisible = val)),
                      const SizedBox(height: 10),
                      _buildDialogTextField(confirmPasswordController, "Confirm Password", isConfirmPasswordVisible,
                              (val) => setDialogState(() => isConfirmPasswordVisible = val)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: isResetLoading ? null : () => Navigator.pop(context), child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: isResetLoading ? null : () async {
                    setDialogState(() => isResetLoading = true);
                    try {
                      if (!isCodeSent) {
                        final email = resetEmailController.text.trim();
                        if (email.isEmpty) throw "Please enter your email";
                        await Supabase.instance.client.auth.resetPasswordForEmail(email);
                        setDialogState(() => isCodeSent = true);
                      } else {
                        final email = resetEmailController.text.trim();
                        await Supabase.instance.client.auth.verifyOTP(token: otpController.text.trim(), type: OtpType.recovery, email: email);
                        await Supabase.instance.client.auth.updateUser(UserAttributes(password: newPasswordController.text.trim()));
                        if (mounted) {
                          Navigator.pop(context);
                          _showSuccessDialog("Password changed successfully! Click OK to log in.");
                        }
                      }
                    } catch (e) {
                      _showSnackBar(e.toString(), isError: true);
                    } finally {
                      setDialogState(() => isResetLoading = false);
                    }
                  },
                  child: isResetLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(isCodeSent ? "Update" : "Send Code"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- UI BUILDING ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // TOP LOGO SECTION
          Expanded(
            flex: 3,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.description, size: 80, color: Color(0xFF42A5F5)),
                  SizedBox(height: 10),
                  Text("NUdge", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
                ],
              ),
            ),
          ),
          // BOTTOM BLUE CONTAINER
          Expanded(
            flex: 7,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
              decoration: const BoxDecoration(
                color: Color(0xFF42A5F5),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(50), topRight: Radius.circular(50)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ADMIN/STUDENT TOGGLE
                    Center(child: _buildRoleToggle()),
                    const SizedBox(height: 25),
                    _buildLabel(_isAdmin ? "Admin Login" : "Email Address"),
                    _buildInput(_emailController, false),
                    const SizedBox(height: 15),
                    _buildLabel("Password"),
                    _buildInput(_passwordController, true),

                    // FORGOT PASSWORD LINK
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _showForgotPasswordDialog,
                        child: const Text("Forgot Password?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildSignInButton(),
                    const SizedBox(height: 20),
                    _buildDivider(),
                    const SizedBox(height: 20),
                    _buildMicrosoftButton(),
                    // ONLY SHOW SIGNUP BUTTON ON STUDENT TAB
                    if (!_isAdmin) ...[
                      const SizedBox(height: 15),
                      _buildCreateAccountButton(),
                    ]
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildRoleToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(30)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _toggleItem("Student", !_isAdmin, () => setState(() => _isAdmin = false)),
          _toggleItem("Admin", _isAdmin, () => setState(() => _isAdmin = true)),
        ],
      ),
    );
  }

  Widget _toggleItem(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(color: active ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(25)),
        child: Text(text, style: TextStyle(color: active ? const Color(0xFF42A5F5) : Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildInput(TextEditingController controller, bool isPass) {
    return TextField(
      controller: controller,
      obscureText: isPass ? !_isPasswordVisible : false,
      decoration: InputDecoration(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        suffixIcon: isPass ? IconButton(
          icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
        ) : null,
      ),
    );
  }

  Widget _buildSignInButton() {
    return SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
      onPressed: _isLoading ? null : _handleSignIn,
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF64B5F6), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Sign In", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ));
  }

  Widget _buildMicrosoftButton() {
    return SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(
      onPressed: () {}, icon: const Icon(Icons.grid_view, color: Colors.orange),
      label: const Text("Continue with Microsoft", style: TextStyle(color: Colors.black87)),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    ));
  }

  Widget _buildCreateAccountButton() {
    return SizedBox(width: double.infinity, height: 50, child: OutlinedButton(
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupPage())),
      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      child: const Text("Create Account", style: TextStyle(color: Colors.white)),
    ));
  }

  Widget _buildLabel(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));

  Widget _buildDivider() => const Row(children: [Expanded(child: Divider(color: Colors.white24)), Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text("Or", style: TextStyle(color: Colors.white70))), Expanded(child: Divider(color: Colors.white24))]);

  Widget _buildDialogTextField(TextEditingController c, String l, bool vis, Function(bool) toggle) {
    return TextField(controller: c, obscureText: !vis, decoration: InputDecoration(labelText: l, border: const OutlineInputBorder(), suffixIcon: IconButton(icon: Icon(vis ? Icons.visibility : Icons.visibility_off), onPressed: () => toggle(!vis))));
  }

  void _showSnackBar(String m, {bool isError = false}) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: isError ? Colors.red : null));

  void _showSuccessDialog(String m) => showDialog(context: context, builder: (c) => AlertDialog(title: const Text("Success"), content: Text(m), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK"))]));
}