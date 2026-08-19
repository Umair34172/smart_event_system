import 'package:flutter/material.dart';
import '../../services/user_service.dart';
import '../../utils/app_colors.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {

  final _formKey = GlobalKey<FormState>();

  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  final UserService _userService = UserService();

  bool hideCurrent = true;
  bool hideNew = true;
  bool hideConfirm = true;

  bool loading = false;

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  // ==================== CHANGE PASSWORD METHOD ====================
  Future<void> changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      loading = true;
    });

    final error = await _userService.changePassword(
      currentPassword: currentController.text.trim(),
      newPassword: newController.text.trim(),
    );

    setState(() {
      loading = false;
    });

    if (!mounted) return;

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password changed successfully"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==================== PASSWORD TEXT FIELD ====================
  Widget passwordField({
    required String title,
    required TextEditingController controller,
    required bool obscure,
    required VoidCallback onTap,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        decoration: InputDecoration(
          labelText: title,
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: onTap,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // ==================== BUILD ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Icon(
                Icons.lock_reset,
                size: 80,
                color: AppColors.primary,
              ),
              const SizedBox(height: 25),

              // ==================== CURRENT PASSWORD ====================
              passwordField(
                title: "Current Password",
                controller: currentController,
                obscure: hideCurrent,
                onTap: () {
                  setState(() {
                    hideCurrent = !hideCurrent;
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Current password is required";
                  }
                  return null;
                },
              ),

              // ==================== NEW PASSWORD ====================
              passwordField(
                title: "New Password",
                controller: newController,
                obscure: hideNew,
                onTap: () {
                  setState(() {
                    hideNew = !hideNew;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Password is required";
                  }

                  if (value.length < 8) {
                    return "Password must be at least 8 characters";
                  }

                  if (!RegExp(r'[A-Z]').hasMatch(value)) {
                    return "Must contain at least one uppercase letter";
                  }

                  if (!RegExp(r'[0-9]').hasMatch(value)) {
                    return "Must contain at least one number";
                  }

                  return null;
                },
              ),

              // ==================== CONFIRM PASSWORD ====================
              passwordField(
                title: "Confirm Password",
                controller: confirmController,
                obscure: hideConfirm,
                onTap: () {
                  setState(() {
                    hideConfirm = !hideConfirm;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Confirm password is required";
                  }

                  if (value != newController.text) {
                    return "Passwords do not match";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // ==================== UPDATE BUTTON ====================
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: loading ? null : changePassword,
                  child: loading
                      ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                      : const Text(
                    "Update Password",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}