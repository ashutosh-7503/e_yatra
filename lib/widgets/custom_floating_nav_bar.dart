import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';

class CustomFloatingNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onItemTapped;
  final VoidCallback onSOSActivated;

  const CustomFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onItemTapped,
    required this.onSOSActivated,
  });

  @override
  State<CustomFloatingNavBar> createState() => _CustomFloatingNavBarState();
}

class _CustomFloatingNavBarState extends State<CustomFloatingNavBar>
    with TickerProviderStateMixin {
  late AnimationController _sosAnimationController;
  late Animation<double> _sosProgressAnimation;

  bool _isSosActive = false;
  bool _sosActivated = false;

  @override
  void initState() {
    super.initState();

    // SOS hold animation controller (3 seconds) - only for progress
    _sosAnimationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _sosProgressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _sosAnimationController, curve: Curves.linear),
    );

    // Listen for SOS completion
    _sosAnimationController.addListener(() {
      if (_sosAnimationController.isCompleted && !_sosActivated) {
        _completeSOS();
      }
    });
  }

  @override
  void dispose() {
    _sosAnimationController.dispose();
    super.dispose();
  }

  void _startSOS() async {
    if (_isSosActive) return;

    setState(() {
      _isSosActive = true;
    });

    // Haptic feedback
    if (await Vibration.hasVibrator() ) {
      Vibration.vibrate(duration: 100);
    }

    _sosAnimationController.forward();
  }

  void _cancelSOS() {
    setState(() {
      _isSosActive = false;
    });

    _sosAnimationController.reset();
  }

  void _completeSOS() {
    setState(() {
      _sosActivated = true;
      _isSosActive = false;
    });

    // Strong haptic feedback for completion
    HapticFeedback.heavyImpact();

    // Call the SOS activation callback
    widget.onSOSActivated();

    // Reset after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _sosActivated = false;
        });
        _sosAnimationController.reset();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 20,
      right: 20,
      bottom: 30,
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.blue.withOpacity(0.1),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Home Button
            _buildNavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              index: 0,
              isSelected: widget.currentIndex == 0,
            ),

            // SOS Button (Elevated)
            _buildSOSButton(),

            // Map Button
            _buildNavItem(
              icon: Icons.map_rounded,
              label: 'Map',
              index: 1,
              isSelected: widget.currentIndex == 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => widget.onItemTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blue.shade600.withOpacity(0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.blue.shade600 : Colors.grey.shade600,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSButton() {
    return GestureDetector(
      onLongPressStart: (_) => _startSOS(),
      onLongPressEnd: (_) => _cancelSOS(),
      onTap: () {
        // Show instruction
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Hold SOS button for 3 seconds to activate emergency',
            ),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      },
      child: AnimatedBuilder(
        animation: _sosProgressAnimation,
        builder: (context, child) {
          return Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _sosActivated
                    ? [Colors.green.shade400, Colors.green.shade600]
                    : [Colors.red.shade500, Colors.red.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: (_sosActivated ? Colors.green : Colors.red)
                      .withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Progress ring - only shown when SOS is being activated
                if (_isSosActive)
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      value: _sosProgressAnimation.value,
                      strokeWidth: 4,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),

                // SOS Icon and Text
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _sosActivated
                            ? Icons.check_rounded
                            : Icons.warning_rounded,
                        size: 28,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _sosActivated ? 'SENT' : 'SOS',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
