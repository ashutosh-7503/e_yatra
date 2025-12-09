import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/translation_provider.dart';
import 'translatable_text.dart';

class LanguageDropdown extends StatefulWidget {
  const LanguageDropdown({super.key});

  @override
  State<LanguageDropdown> createState() => _LanguageDropdownState();
}

class _LanguageDropdownState extends State<LanguageDropdown> {
  @override
  Widget build(BuildContext context) {
    return Consumer<TranslationProvider>(
      builder: (context, translationProvider, child) {
        final selectedLanguage = translationProvider.currentLanguage;
        final languages = translationProvider.supportedLanguages;
        final isTranslating = translationProvider.isTranslating;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade900.withOpacity(0.3),
            borderRadius: BorderRadius.circular(15),
          ),
          child: PopupMenuButton<String>(
            onSelected: (String value) async {
              await translationProvider.changeLanguage(value);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: TranslatableText('Language changed to $value'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) {
              return languages.entries.map((entry) {
                return PopupMenuItem<String>(
                  value: entry.key,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.value['flag']!,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        entry.value['name']!,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList();
            },
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  languages[selectedLanguage]!['flag']!,
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 4),
                if (isTranslating)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.blue.shade300,
                      ),
                    ),
                  )
                else
                  Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.blue.shade300,
                    size: 18,
                  ),
              ],
            ),
            color: Colors.grey.shade100,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            offset: const Offset(0, 40),
          ),
        );
      },
    );
  }
}
