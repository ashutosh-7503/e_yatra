import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/email_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/translatable_text.dart';
// import '../widgets/translatable_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emergencyContact1Controller = TextEditingController();
  final _emergencyContact2Controller = TextEditingController();

  bool _emailNotifications = true;
  bool _locationSharing = true;
  bool _emergencyAlerts = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    // Load user data from storage (SharedPreferences, etc.)
    // For demo purposes, using placeholder data
    _nameController.text = 'John Doe';
    _emailController.text = 'john.doe@example.com';
    _phoneController.text = '+1-234-567-8900';
    _emergencyContact1Controller.text = 'emergency1@example.com';
    _emergencyContact2Controller.text = 'emergency2@example.com';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _emergencyContact1Controller.dispose();
    _emergencyContact2Controller.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              TranslatableText(
                'Saving settings...',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: Colors.blue.shade600,
        ),
      );

      // Save to storage (SharedPreferences, database, etc.)
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: TranslatableText(
              'Settings saved successfully!',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.green.shade600,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _testEmailService() async {
    if (_emergencyContact1Controller.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              TranslatableText(
                'Testing email service...',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
            ],
          ),
          backgroundColor: Colors.orange.shade600,
        ),
      );

      bool success = false;
      if (EmailService.isConfigured()) {
        success = await EmailService.sendSafetyAlertEmail(
          recipientEmail: _emergencyContact1Controller.text,
          recipientName: 'Emergency Contact',
          userName: _nameController.text,
          alertMessage:
              'This is a test message from E-Yatra app. Email service is working correctly.',
          userLocation: 'Test Location',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Test email sent successfully!'
                  : EmailService.isConfigured()
                  ? 'Failed to send test email. Please check your settings.'
                  : 'Email service not configured. Please set up Mailjet API keys.',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: success
                ? Colors.green.shade600
                : Colors.red.shade600,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter an emergency contact email first.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: Colors.orange.shade600,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: TranslatableText(
          'Settings',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.grey.shade800,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section
              _buildSectionHeader('Profile Information'),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _nameController,
                hintText: 'Enter your full name',
                labelText: 'Full Name',
                prefixIcon: Icons.person,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                hintText: 'Enter your email address',
                labelText: 'Email Address',
                prefixIcon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your email';
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value!)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                hintText: 'Enter your phone number',
                labelText: 'Phone Number',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) => value?.isEmpty ?? true
                    ? 'Please enter your phone number'
                    : null,
              ),

              const SizedBox(height: 32),

              // Emergency Contacts Section
              _buildSectionHeader('Emergency Contacts'),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emergencyContact1Controller,
                hintText: 'Enter emergency contact email',
                labelText: 'Emergency Contact 1 (Email)',
                prefixIcon: Icons.emergency,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true)
                    return 'Please enter emergency contact email';
                  if (!RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  ).hasMatch(value!)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emergencyContact2Controller,
                hintText: 'Enter second emergency contact email (optional)',
                labelText: 'Emergency Contact 2 (Email)',
                prefixIcon: Icons.emergency_share,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isNotEmpty ?? false) {
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value!)) {
                      return 'Please enter a valid email';
                    }
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Privacy & Security Section
              _buildSectionHeader('Privacy & Security'),
              const SizedBox(height: 16),
              _buildSwitchTile(
                'Email Notifications',
                'Receive safety alerts and trip updates via email',
                _emailNotifications,
                (value) => setState(() => _emailNotifications = value),
                Icons.email,
              ),
              _buildSwitchTile(
                'Location Sharing',
                'Share your location in emergency situations',
                _locationSharing,
                (value) => setState(() => _locationSharing = value),
                Icons.location_on,
              ),
              _buildSwitchTile(
                'Emergency Alerts',
                'Enable SOS and emergency alert system',
                _emergencyAlerts,
                (value) => setState(() => _emergencyAlerts = value),
                Icons.warning,
              ),

              const SizedBox(height: 32),

              // Email Service Status
              _buildSectionHeader('Email Service Status'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: EmailService.isConfigured()
                      ? Colors.green.shade800.withOpacity(0.3)
                      : Colors.red.shade800.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: EmailService.isConfigured()
                        ? Colors.green.shade600
                        : Colors.red.shade600,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      EmailService.isConfigured()
                          ? Icons.check_circle
                          : Icons.error,
                      color: EmailService.isConfigured()
                          ? Colors.green.shade400
                          : Colors.red.shade400,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TranslatableText(
                            EmailService.isConfigured()
                                ? 'Email Service Active'
                                : 'Email Service Not Configured',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          TranslatableText(
                            EmailService.isConfigured()
                                ? 'SOS emails will be sent to emergency contacts'
                                : 'Please configure Mailjet API keys in email_config.dart',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey.shade300,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onPressed: _testEmailService,
                      text: 'Test Email Service',
                      backgroundColor: Colors.orange.shade600,
                      icon: Icons.send,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      onPressed: _saveSettings,
                      text: 'Save Settings',
                      icon: Icons.save,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade400, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TranslatableText(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                TranslatableText(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.blue.shade400,
            activeTrackColor: Colors.blue.shade800,
            inactiveThumbColor: Colors.grey.shade600,
            inactiveTrackColor: Colors.grey.shade700,
          ),
        ],
      ),
    );
  }
}
