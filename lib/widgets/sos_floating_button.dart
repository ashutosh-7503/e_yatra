import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vibration/vibration.dart';

class SOSFloatingButton extends StatefulWidget {
  final VoidCallback onSOSActivated;

  const SOSFloatingButton({super.key, required this.onSOSActivated});

  @override
  State<SOSFloatingButton> createState() => _SOSFloatingButtonState();
}

class _SOSFloatingButtonState extends State<SOSFloatingButton>
    with TickerProviderStateMixin {
  late AnimationController _sosAnimationController;
  late Animation<double> _sosProgressAnimation;

  bool _isSosActive = false;
  bool _sosActivated = false;
  bool _isVibrating = false;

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
    _stopContinuousVibration();
    super.dispose();
  }

  void _startContinuousVibration() async {
    _isVibrating = true;
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true && _isVibrating) {
      // Start continuous vibration for 3 seconds
      Vibration.vibrate(duration: 3000);
    }
  }

  void _stopContinuousVibration() {
    _isVibrating = false;
    Vibration.cancel();
  }

  void _startSOS() {
    if (_sosActivated) return;

    setState(() {
      _isSosActive = true;
    });

    // Start haptic feedback
    HapticFeedback.heavyImpact();

    // Start progress animation
    _sosAnimationController.forward();

    // Start continuous vibration
    _startContinuousVibration();
  }

  void _cancelSOS() {
    if (_sosActivated) return;

    setState(() {
      _isSosActive = false;
    });

    // Reset animation
    _sosAnimationController.reset();

    // Stop continuous vibration
    _stopContinuousVibration();

    // Light haptic feedback for cancel
    HapticFeedback.lightImpact();
  }

  void _completeSOS() {
    setState(() {
      _sosActivated = true;
      _isSosActive = false;
    });

    // Stop continuous vibration
    _stopContinuousVibration();

    // Strong haptic feedback for completion
    HapticFeedback.heavyImpact();

    // Final vibration pattern
    Vibration.hasVibrator().then((hasVibrator) {
      if (hasVibrator == true) {
        Vibration.vibrate(pattern: [0, 500, 200, 500]);
      }
    });

    // Reset animation and call callback
    _sosAnimationController.reset();
    widget.onSOSActivated();

    // Reset activated state after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _sosActivated = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70, // Increased from 70
      height: 70, // Increased from 70
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Progress ring - made more visible
          if (_isSosActive)
            AnimatedBuilder(
              animation: _sosProgressAnimation,
              builder: (context, child) {
                return SizedBox(
                  width: 85, // Increased from 65
                  height: 85, // Increased from 65
                  child: CircularProgressIndicator(
                    value: _sosProgressAnimation.value,
                    strokeWidth: 5, // Increased from 4
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                    backgroundColor: Colors.white.withOpacity(
                      0.4,
                    ), // Increased opacity
                  ),
                );
              },
            ),

          // SOS Button
          GestureDetector(
            onTapDown: (_) => _startSOS(),
            onTapUp: (_) => _cancelSOS(),
            onTapCancel: () => _cancelSOS(),
            child: Container(
              width: 60, // Custom container for better control
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.red.shade600,
                // No shadow/elevation for cleaner look
              ),
              child: Center(
                child: Text(
                  'SOS',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20, // Increased from 16
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
