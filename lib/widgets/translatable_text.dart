import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/translation_provider.dart';

class TranslatableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool softWrap;

  const TranslatableText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap = true,
  });

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  late TranslationProvider _translationProvider;
  String _displayText = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _translationProvider = TranslationProvider();
    _displayText = widget.text;
    _loadTranslation();

    // Listen to language changes
    _translationProvider.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    _translationProvider.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    _loadTranslation();
  }

  Future<void> _loadTranslation() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final translatedText = await _translationProvider.getTranslatedText(
        widget.text,
      );
      if (mounted) {
        setState(() {
          _displayText = translatedText;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _displayText = widget.text; // Fallback to original text
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return SizedBox(
        width: 100,
        height: 20,
        child: LinearProgressIndicator(
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
        ),
      );
    }

    return Text(
      _displayText,
      style: widget.style,
      textAlign: widget.textAlign,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      softWrap: widget.softWrap,
    );
  }
}

// Extension for easy usage
extension TranslatableTextExtension on String {
  Widget toTranslatableText({
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    bool softWrap = true,
  }) {
    return TranslatableText(
      this,
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
    );
  }
}

// Commonly used translatable text styles
class TranslatableTextStyles {
  static Widget heading1(String text, {Color? color}) {
    return TranslatableText(
      text,
      style: GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: color ?? Colors.white,
      ),
    );
  }

  static Widget heading2(String text, {Color? color}) {
    return TranslatableText(
      text,
      style: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? Colors.white,
      ),
    );
  }

  static Widget body(String text, {Color? color}) {
    return TranslatableText(
      text,
      style: GoogleFonts.poppins(fontSize: 14, color: color ?? Colors.white70),
    );
  }

  static Widget caption(String text, {Color? color}) {
    return TranslatableText(
      text,
      style: GoogleFonts.poppins(fontSize: 12, color: color ?? Colors.white60),
    );
  }
}
