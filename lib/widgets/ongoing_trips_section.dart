import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/trip_details_screen.dart';
import 'translatable_text.dart';

class OngoingTripsSection extends StatelessWidget {
  const OngoingTripsSection({super.key});

  final List<TripData> _sampleTrips = const [
    TripData(
      id: '#4342301',
      from: 'Mumbai',
      to: 'Goa',
      travelDate: '2025-09-15',
      endDate: '2025-09-18',
      status: 'Active',
      tripType: 'Leisure',
    ),
    TripData(
      id: '#243423322',
      from: 'Delhi',
      to: 'Manali',
      travelDate: '2025-09-20',
      endDate: '2025-09-25',
      status: 'Upcoming',
      tripType: 'Adventure',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    if (_sampleTrips.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TranslatableText(
              'Ongoing Trips',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade200,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to all trips screen
              },
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.blue.shade300,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _sampleTrips.length,
            itemBuilder: (context, index) {
              final trip = _sampleTrips[index];
              return Padding(
                padding: EdgeInsets.only(
                  right: index == _sampleTrips.length - 1 ? 0 : 15,
                ),
                child: _buildTripCard(context, trip),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTripCard(BuildContext context, TripData trip) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TripDetailsScreen(trip: trip),
          ),
        );
      },
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade700, Colors.blue.shade900],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: trip.status == 'Active'
                    ? Colors.green.shade400
                    : Colors.orange.shade400,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                trip.status,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Trip Route
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.from,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'From',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        trip.to,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'To',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Trip Dates
            Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.white70, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${_formatDate(trip.travelDate)} - ${_formatDate(trip.endDate)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String date) {
    final DateTime dateTime = DateTime.parse(date);
    final List<String> months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]}';
  }
}

class TripData {
  final String id;
  final String from;
  final String to;
  final String travelDate;
  final String endDate;
  final String status;
  final String tripType;

  const TripData({
    required this.id,
    required this.from,
    required this.to,
    required this.travelDate,
    required this.endDate,
    required this.status,
    required this.tripType,
  });
}
