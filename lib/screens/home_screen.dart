import 'package:e_yatra/widgets/translatable_text.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/trip_planning_card.dart';
import '../widgets/ongoing_trips_section.dart';
import '../widgets/language_dropdown.dart';
import 'chatbot_webview_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                100,
              ), // Added bottom padding for nav bar
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ...existing code...
                  // Header Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TranslatableText(
                            'Welcome to',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: Colors.grey.shade400,
                            ),
                          ),
                          TranslatableText(
                            'E-Yatra',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade300,
                            ),
                          ),
                          TranslatableText(
                            'Safe Travel, Memorable Journeys',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.grey.shade400,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const LanguageDropdown(),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Trip Planning Card
                  const OngoingTripsSection(),

                  const SizedBox(height: 25),

                  const TripPlanningCard(),

                  // Ongoing Trips Section
                  const SizedBox(height: 25),

                  // Quick Actions Section
                  TranslatableText(
                    'Quick Actions',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade200,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Quick Actions Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1.2,
                    children: [
                      _buildQuickActionCard(
                        title: 'Emergency',
                        subtitle: 'SOS Alert',
                        icon: Icons.emergency,
                        color: Colors.red,
                        onTap: () {
                          // TODO: Emergency functionality
                        },
                      ),
                      _buildQuickActionCard(
                        title: 'Safety Score',
                        subtitle: 'Check Status',
                        icon: Icons.security,
                        color: Colors.green,
                        onTap: () {
                          // TODO: Safety score functionality
                        },
                      ),
                      _buildQuickActionCard(
                        title: 'Settings',
                        subtitle: 'Preferences',
                        icon: Icons.settings,
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                      _buildQuickActionCard(
                        title: 'Share Trip',
                        subtitle: 'With Friends',
                        icon: Icons.share,
                        color: Colors.orange,
                        onTap: () {
                          // TODO: Share trip functionality
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Chatbot Floating Action Button positioned above bottom nav
          Positioned(
            right: 20,
            bottom: 90, // Position above the bottom navigation bar
            child: SizedBox(
              width: 70,
              height: 70,
              child: FloatingActionButton(
                onPressed: _openChatbot,
                backgroundColor: Colors.deepPurple.shade600,
                elevation: 12,
                heroTag: "chatbot_fab", // Unique hero tag to avoid conflicts
                child: Icon(Icons.smart_toy, color: Colors.white, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openChatbot() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChatbotWebViewScreen()),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade800,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            TranslatableText(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade200,
              ),
            ),
            // TranslatableText(
            //   subtitle,
            //   style: GoogleFonts.poppins(
            //     fontSize: 12,
            //     color: Colors.grey.shade400,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}
