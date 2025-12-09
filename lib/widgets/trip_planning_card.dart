import 'package:e_yatra/screens/trip_details_screen.dart';
import 'package:e_yatra/widgets/header_section.dart';
import 'package:e_yatra/widgets/ongoing_trips_section.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/utils/utils.dart';

class TripPlanningCard extends StatefulWidget {
  const TripPlanningCard({super.key});

  @override
  State<TripPlanningCard> createState() => _TripPlanningCardState();
}

class _TripPlanningCardState extends State<TripPlanningCard> {
  final TextEditingController _fromController = TextEditingController();
  final TextEditingController _toController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.blue.shade300,
              onPrimary: Colors.black,
              surface: Colors.grey.shade800,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _startPlanningTrip() {
    if (_fromController.text.isEmpty || _toController.text.isEmpty) {
      AppUtils.showErrorSnackBar(
        context,
        'Please fill in both From and To locations',
      );
      return;
    }

    if (_selectedDate == null) {
      AppUtils.showErrorSnackBar(context, 'Please select a travel date');
      return;
    }

    // TODO: Navigate to trip planning screen
    // AppUtils.showSuccessSnackBar(
    //   context,
    //   'Planning trip from ${_fromController.text} to ${_toController.text} on ${_selectedDate?.day}/${_selectedDate?.month}/${_selectedDate?.year}',
    // );x
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripDetailsScreen(
          trip: TripData(
            id: '#23432GFGD',
            from: _fromController.text.trim(),
            to: _toController.text.trim(),
            travelDate: _selectedDate!.toIso8601String(),
            endDate: _selectedDate!.toIso8601String(),
            status: "Not Started",
            tripType: "Adventure",
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Plan Your Trip Header
          const HeaderSection(),

          const SizedBox(height: 20), // Reduced from 25
          // From Field
          _buildLocationField(
            controller: _fromController,
            label: 'From',
            hint: 'Enter departure location',
            icon: Icons.my_location,
            iconColor: Colors.green,
          ),

          const SizedBox(height: 12), // Reduced from 15
          // To Field
          _buildLocationField(
            controller: _toController,
            label: 'To',
            hint: 'Enter destination',
            icon: Icons.location_on,
            iconColor: Colors.red,
          ),

          const SizedBox(height: 12), // Reduced from 15
          // Date Picker Field
          GestureDetector(
            onTap: _selectDate,
            child: Container(
              height: 60, // Fixed height to match other fields
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ), // Reduced padding
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade600),
                borderRadius: BorderRadius.circular(15),
                color: Colors.grey.shade700,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6), // Reduced padding
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.calendar_today,
                      color: Colors.orange.shade600,
                      size: 18, // Smaller icon to match other fields
                    ),
                  ),
                  const SizedBox(width: 10), // Reduced spacing
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment:
                          MainAxisAlignment.center, // Center content
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Travel Date',
                          style: GoogleFonts.poppins(
                            fontSize: 11, // Reduced to match other labels
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _selectedDate != null
                              ? '${_selectedDate?.day}/${_selectedDate?.month}/${_selectedDate?.year}'
                              : 'Select your travel date',
                          style: GoogleFonts.poppins(
                            fontSize: 15, // Reduced to match input text
                            color: _selectedDate != null
                                ? Colors.grey.shade200
                                : Colors.grey.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.grey.shade500,
                    size: 14, // Smaller arrow icon
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20), // Reduced from 25
          // Start Planning Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _startPlanningTrip,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor: Colors.blue.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.explore, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    'Start Planning Your Trip',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      height: 60, // Fixed height to control space
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade600),
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey.shade700,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6), // Reduced padding
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 18,
            ), // Slightly smaller icon
          ),
          const SizedBox(width: 10), // Reduced spacing
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment:
                  MainAxisAlignment.center, // Center content vertically
              mainAxisSize: MainAxisSize.min, // Take minimum required space
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11, // Reduced font size
                    color: Colors.grey.shade400,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: GoogleFonts.poppins(
                      fontSize: 15, // Reduced font size
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade200,
                    ),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: GoogleFonts.poppins(
                        color: Colors.grey.shade500,
                        fontSize: 15, // Consistent font size
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero, // Remove all padding
                      isDense: true, // Make the field more compact
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
