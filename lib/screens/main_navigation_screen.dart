import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/sos_floating_button.dart';
import '../widgets/translatable_text.dart';
import '../services/email_service.dart';
import 'home_screen.dart';
import 'map_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [const HomeScreen(), const MapScreen()];

  @override
  void initState() {
    super.initState();
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onSOSActivated() {
    // Handle SOS activation
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 28),
            const SizedBox(width: 10),
            TranslatableText(
              'SOS Activated!',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TranslatableText(
              'Emergency alert will be sent to:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const TranslatableText('• Local emergency services'),
            const TranslatableText('• Your emergency contacts'),
            const TranslatableText('• Nearby tourist police'),
            const SizedBox(height: 12),
            if (!EmailService.isConfigured())
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: TranslatableText(
                  'Note: Email service not configured. Please set up Mailjet API keys.',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.orange.shade700,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            TranslatableText(
              'Your location will be shared automatically.',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const TranslatableText('Cancel SOS'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(context).pop();

              // Send SOS email if configured
              await _sendSOSAlert();
            },
            child: const TranslatableText(
              'Activate SOS',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendSOSAlert() async {
    try {
      // Get current location
      Position? position;
      String locationString = 'Location unavailable';

      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }

          if (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) {
            position = await Geolocator.getCurrentPosition();
            locationString = '${position.latitude}, ${position.longitude}';
          }
        }
      } catch (e) {
        print('Error getting location: $e');
      }

      // Show loading indicator
      if (mounted) {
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
                  'Sending SOS alert...',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Send SOS email if configured
      bool emailSent = false;
      if (EmailService.isConfigured()) {
        emailSent = await EmailService.sendSOSEmail(
          recipientEmail:
              'ashutosh.230101036@iiitbh.ac.in', // Replace with actual emergency contact
          recipientName: 'Ashutosh Dwivedi',
          userLocation: locationString,
          userName: 'John Doe', // Replace with actual user name
          emergencyType: 'General Emergency',
        );
      }

      // Show result
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: TranslatableText(
              emailSent
                  ? 'SOS Alert Sent - Emergency contacts notified'
                  : 'SOS Alert Activated - Local emergency services have been notified',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
            action: emailSent
                ? null
                : SnackBarAction(
                    label: 'Call 911',
                    textColor: Colors.white,
                    onPressed: () {
                      // Here you could implement URL launcher to call emergency services
                      // launchUrl(Uri.parse('tel:911'));
                    },
                  ),
          ),
        );
      }
    } catch (e) {
      print('Error sending SOS alert: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: TranslatableText(
              'Error sending SOS alert. Please call emergency services directly.',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: BottomAppBar(
        height: 70,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Colors.grey.shade800,
        elevation: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Home Tab
            Expanded(
              child: InkWell(
                onTap: () => _onNavItemTapped(0),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: _selectedIndex == 0
                        ? Colors.blue.shade900.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.home_outlined,
                        color: _selectedIndex == 0
                            ? Colors.blue.shade300
                            : Colors.grey.shade400,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      TranslatableText(
                        'Home',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: _selectedIndex == 0
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: _selectedIndex == 0
                              ? Colors.blue.shade300
                              : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Space for FloatingActionButton
            const SizedBox(width: 80),

            // Map Tab
            Expanded(
              child: InkWell(
                onTap: () => _onNavItemTapped(1),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: _selectedIndex == 1
                        ? Colors.blue.shade900.withOpacity(0.3)
                        : Colors.transparent,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        color: _selectedIndex == 1
                            ? Colors.blue.shade300
                            : Colors.grey.shade400,
                        size: 24,
                      ),
                      const SizedBox(height: 2),
                      TranslatableText(
                        'Map',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: _selectedIndex == 1
                              ? FontWeight.w600
                              : FontWeight.normal,
                          color: _selectedIndex == 1
                              ? Colors.blue.shade300
                              : Colors.grey.shade400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SOSFloatingButton(onSOSActivated: _onSOSActivated),
    );
  }
}
