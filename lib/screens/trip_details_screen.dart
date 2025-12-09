import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/ongoing_trips_section.dart';
import '../services/ai_itinerary_service.dart';

class TripDetailsScreen extends StatefulWidget {
  final TripData trip;

  const TripDetailsScreen({super.key, required this.trip});

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isGeneratingItinerary = false;

  // Sample itinerary data
  final List<ItineraryItem> _itinerary = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  IconData _getIconForActivity(String title) {
    final lowerTitle = title.toLowerCase();

    if (lowerTitle.contains('hotel') ||
        lowerTitle.contains('check') ||
        lowerTitle.contains('accommodation')) {
      return Icons.hotel;
    } else if (lowerTitle.contains('beach') || lowerTitle.contains('swim')) {
      return Icons.beach_access;
    } else if (lowerTitle.contains('food') ||
        lowerTitle.contains('lunch') ||
        lowerTitle.contains('dinner') ||
        lowerTitle.contains('breakfast') ||
        lowerTitle.contains('restaurant') ||
        lowerTitle.contains('eat')) {
      return Icons.restaurant;
    } else if (lowerTitle.contains('photo') ||
        lowerTitle.contains('camera') ||
        lowerTitle.contains('sunset') ||
        lowerTitle.contains('sunrise') ||
        lowerTitle.contains('view')) {
      return Icons.camera_alt;
    } else if (lowerTitle.contains('transport') ||
        lowerTitle.contains('taxi') ||
        lowerTitle.contains('bus') ||
        lowerTitle.contains('flight') ||
        lowerTitle.contains('train')) {
      return Icons.directions;
    } else if (lowerTitle.contains('shop') ||
        lowerTitle.contains('market') ||
        lowerTitle.contains('buy')) {
      return Icons.shopping_bag;
    } else if (lowerTitle.contains('museum') ||
        lowerTitle.contains('gallery') ||
        lowerTitle.contains('art')) {
      return Icons.museum;
    } else if (lowerTitle.contains('park') ||
        lowerTitle.contains('garden') ||
        lowerTitle.contains('nature')) {
      return Icons.park;
    } else if (lowerTitle.contains('entertainment') ||
        lowerTitle.contains('show') ||
        lowerTitle.contains('movie') ||
        lowerTitle.contains('theater')) {
      return Icons.theater_comedy;
    } else {
      return Icons.place; // Default icon
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Trip Details',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: Colors.white),
            onPressed: () {
              // TODO: Share trip details
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: BorderRadius.circular(25),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Colors.blue.shade600,
                borderRadius: BorderRadius.circular(25),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey.shade400,
              labelStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Tab(text: 'Digital ID'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Tab(text: 'Itinerary'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildDigitalIDTab(), _buildItineraryTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalIDTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Digital ID Card
          ClipPath(
            clipper: NotchedCardClipper(),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.blue.shade600,
                    Colors.blue.shade800,
                    Colors.purple.shade800,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'E-Yatra',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Digital Tourist ID',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.qr_code,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Trip Information
                  _buildIDInfoRow('Trip ID:', widget.trip.id.toUpperCase()),
                  _buildIDInfoRow('From:', widget.trip.from),
                  _buildIDInfoRow('To:', widget.trip.to),
                  _buildIDInfoRow(
                    'Travel Date:',
                    _formatFullDate(widget.trip.travelDate),
                  ),
                  _buildIDInfoRow(
                    'End Date:',
                    _formatFullDate(widget.trip.endDate),
                  ),
                  _buildIDInfoRow('Status:', widget.trip.status),
                  _buildIDInfoRow('Type:', widget.trip.tripType),

                  const SizedBox(height: 8),

                  // Traveler Info (Sample)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Traveler Information',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _buildIDInfoRow('Name:', 'John Doe'),
                        _buildIDInfoRow('Contact:', '+91 9876543210'),
                        _buildIDInfoRow('Emergency:', '+91 9123456789'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Download ID as PDF
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.download),
                  label: Text(
                    'Download',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Share digital ID
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.share),
                  label: Text(
                    'Share',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _itinerary.length,
            itemBuilder: (context, index) {
              final item = _itinerary[index];
              final isLast = index == _itinerary.length - 1;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline
                  Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade600,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, color: Colors.white, size: 20),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 60,
                          color: Colors.grey.shade600,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                        ),
                    ],
                  ),

                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(bottom: isLast ? 0 : 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade600,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.time,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _itinerary.removeAt(index);
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Itinerary item deleted',
                                            style: GoogleFonts.poppins(),
                                          ),
                                          backgroundColor:
                                              Colors.orange.shade600,
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.red.shade300,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.location,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.blue.shade300,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),

        // Button Section - Two buttons stacked vertically
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // AI Generate Itinerary Button (NEW)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isGeneratingItinerary
                      ? null
                      : _generateAIItinerary,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 3,
                  ),
                  icon: _isGeneratingItinerary
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.auto_awesome, size: 22),
                  label: Text(
                    _isGeneratingItinerary
                        ? 'Generating Itinerary...'
                        : '✨ Generate Itinerary (AI)',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Manual Add Itinerary Button (EXISTING)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showAddItineraryDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.add_circle_outline, size: 22),
                  label: Text(
                    'Add Itinerary Item',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIDInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFullDate(String date) {
    final DateTime dateTime = DateTime.parse(date);
    final List<String> months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]}, ${dateTime.year}';
  }

  // Add this method to generate AI itinerary
  Future<void> _generateAIItinerary() async {
    if (!AIItineraryService.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'AI service not configured. Please set up Google AI API key.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange.shade600,
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
      return;
    }

    setState(() {
      _isGeneratingItinerary = true;
    });

    try {
      final newItems = await AIItineraryService.generateItinerary(
        from: widget.trip.from,
        to: widget.trip.to,
        startDate: widget.trip.travelDate,
        endDate: widget.trip.endDate,
        tripType: widget.trip.tripType,
        existingItems: _itinerary,
      );

      if (mounted) {
        setState(() {
          _itinerary.addAll(newItems);
          _isGeneratingItinerary = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${newItems.length} AI-generated itinerary items added! ✨',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.purple.shade600,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Undo',
              textColor: Colors.white,
              onPressed: () {
                setState(() {
                  // Remove the last 'newItems.length' items
                  for (
                    int i = 0;
                    i < newItems.length && _itinerary.isNotEmpty;
                    i++
                  ) {
                    _itinerary.removeLast();
                  }
                });
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGeneratingItinerary = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to generate itinerary: ${e.toString().contains('API') ? 'API Error' : 'Network Error'}',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _generateAIItinerary,
            ),
          ),
        );
      }
    }
  }

  void _showAddItineraryDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController locationController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController timeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade800,
        title: Text(
          'Add Itinerary Item',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Time Field
              TextField(
                controller: timeController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Time (e.g., 09:00 AM)',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade600),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title Field
              TextField(
                controller: titleController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Activity Title',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade600),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Location Field
              TextField(
                controller: locationController,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Location',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade600),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Description Field
              TextField(
                controller: descriptionController,
                maxLines: 2,
                style: GoogleFonts.poppins(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Description',
                  labelStyle: GoogleFonts.poppins(color: Colors.grey.shade400),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade600),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.blue.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey.shade400),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isEmpty ||
                  locationController.text.trim().isEmpty ||
                  timeController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Please fill in all required fields',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: Colors.red.shade600,
                  ),
                );
                return;
              }

              // Add the itinerary item to the list
              setState(() {
                _itinerary.add(
                  ItineraryItem(
                    time: timeController.text.trim(),
                    title: titleController.text.trim(),
                    location: locationController.text.trim(),
                    description: descriptionController.text.trim().isEmpty
                        ? 'No description provided'
                        : descriptionController.text.trim(),
                    icon: _getIconForActivity(titleController.text.trim()),
                  ),
                );
              });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Itinerary item added successfully!',
                    style: GoogleFonts.poppins(),
                  ),
                  backgroundColor: Colors.green.shade600,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
            ),
            child: Text(
              'Add Item',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class ItineraryItem {
  final String time;
  final String title;
  final String location;
  final String description;
  final IconData icon;

  const ItineraryItem({
    required this.time,
    required this.title,
    required this.location,
    required this.description,
    required this.icon,
  });
}

class NotchedCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    const double notchRadius = 10.0; // Reduced from 20.0
    const double borderRadius = 20.0;

    // Start from top-left with border radius
    path.moveTo(borderRadius, 0);

    // Top edge with notch (slightly left of center)
    path.lineTo(size.width * 0.35, 0); // Changed from 0.4 to 0.35

    // Create smaller circular notch on the top
    path.arcToPoint(
      Offset(size.width * 0.5, 0), // Changed from 0.6 to 0.5 (smaller notch)
      radius: const Radius.circular(notchRadius),
      clockwise: false,
    );

    // Continue top edge
    path.lineTo(size.width - borderRadius, 0);
    path.arcToPoint(
      Offset(size.width, borderRadius),
      radius: const Radius.circular(borderRadius),
    );

    // Right edge
    path.lineTo(size.width, size.height - borderRadius);
    path.arcToPoint(
      Offset(size.width - borderRadius, size.height),
      radius: const Radius.circular(borderRadius),
    );

    // Bottom edge with notch (slightly right of center)
    path.lineTo(size.width * 0.65, size.height); // Changed from 0.6 to 0.65

    // Create smaller circular notch on the bottom
    path.arcToPoint(
      Offset(
        size.width * 0.5,
        size.height,
      ), // Changed from 0.4 to 0.5 (smaller notch)
      radius: const Radius.circular(notchRadius),
      clockwise: false,
    );

    // Continue bottom edge
    path.lineTo(borderRadius, size.height);
    path.arcToPoint(
      Offset(0, size.height - borderRadius),
      radius: const Radius.circular(borderRadius),
    );

    // Left edge
    path.lineTo(0, borderRadius);
    path.arcToPoint(
      Offset(borderRadius, 0),
      radius: const Radius.circular(borderRadius),
    );

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
