import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../screens/trip_details_screen.dart';
import 'ai_config.dart';

class AIItineraryService {
  static GenerativeModel? _model;

  static GenerativeModel get model {
    _model ??= GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AIConfig.apiKey,
    );
    return _model!;
  }

  static Future<List<ItineraryItem>> generateItinerary({
    required String from,
    required String to,
    required String startDate,
    required String endDate,
    required String tripType,
    required List<ItineraryItem> existingItems,
  }) async {
    try {
      final String prompt = _buildPrompt(
        from: from,
        to: to,
        startDate: startDate,
        endDate: endDate,
        tripType: tripType,
        existingItems: existingItems,
      );

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (response.text != null) {
        return _parseItineraryResponse(response.text!);
      } else {
        throw Exception('No response from Gemini AI');
      }
    } catch (e) {
      print('Error generating itinerary with Gemini: $e');
      // Return fallback itinerary if API fails
      return _getFallbackItinerary(to);
    }
  }

  static String _buildPrompt({
    required String from,
    required String to,
    required String startDate,
    required String endDate,
    required String tripType,
    required List<ItineraryItem> existingItems,
  }) {
    final existingItemsText = existingItems.isEmpty
        ? "No existing items"
        : existingItems
              .map((item) => "${item.time}: ${item.title} at ${item.location}")
              .join(", ");

    return '''
Create a detailed travel itinerary for a trip from $from to $to.

Trip Details:
- Trip Type: $tripType
- Start Date: $startDate
- End Date: $endDate
- Existing Items: $existingItemsText

Please generate 4-6 new itinerary items that don't conflict with existing ones.
Focus on popular attractions, local cuisine, cultural experiences, and activities specific to $to.

IMPORTANT: Format each item EXACTLY as follows (one per line):
TIME|TITLE|LOCATION|DESCRIPTION

Examples:
09:00 AM|Visit Red Fort|Red Fort, Delhi|Explore the historic Mughal fortress and learn about Indian history
02:00 PM|Lunch at Local Restaurant|Connaught Place|Try authentic North Indian cuisine including dal makhani and naan
06:00 PM|Sunset at India Gate|India Gate, New Delhi|Photography session and evening stroll around the monument

Requirements:
- Use realistic times in 12-hour format (e.g., 09:00 AM, 02:30 PM)
- Avoid conflicts with existing items: $existingItemsText
- Include diverse activities: sightseeing, food, culture, shopping
- Consider local attractions and popular spots in $to
- Make descriptions engaging and informative (15-25 words)
- Each line must follow: TIME|TITLE|LOCATION|DESCRIPTION

Generate 4-6 items now:''';
  }

  static List<ItineraryItem> _parseItineraryResponse(String response) {
    final List<ItineraryItem> items = [];
    final lines = response.split('\n');

    for (String line in lines) {
      line = line.trim();
      if (line.isEmpty || !line.contains('|')) continue;

      final parts = line.split('|');
      if (parts.length >= 4) {
        try {
          final time = parts[0].trim();
          final title = parts[1].trim();
          final location = parts[2].trim();
          final description = parts[3].trim();

          // Validate that we have meaningful content
          if (time.isNotEmpty && title.isNotEmpty && location.isNotEmpty) {
            items.add(
              ItineraryItem(
                time: time,
                title: title,
                location: location,
                description: description.isEmpty
                    ? 'Exciting activity to explore'
                    : description,
                icon: _getIconForActivity(title),
              ),
            );
          }
        } catch (e) {
          print('Error parsing line: $line - $e');
          continue;
        }
      }
    }

    // If parsing failed or returned empty, use fallback
    return items.isEmpty ? _getFallbackItinerary("destination") : items;
  }

  static IconData _getIconForActivity(String title) {
    final lowerTitle = title.toLowerCase();

    if (lowerTitle.contains('hotel') ||
        lowerTitle.contains('check') ||
        lowerTitle.contains('accommodation')) {
      return Icons.hotel;
    } else if (lowerTitle.contains('beach') ||
        lowerTitle.contains('swim') ||
        lowerTitle.contains('water')) {
      return Icons.beach_access;
    } else if (lowerTitle.contains('food') ||
        lowerTitle.contains('lunch') ||
        lowerTitle.contains('dinner') ||
        lowerTitle.contains('breakfast') ||
        lowerTitle.contains('restaurant') ||
        lowerTitle.contains('eat')) {
      return Icons.restaurant;
    } else if (lowerTitle.contains('museum') ||
        lowerTitle.contains('gallery') ||
        lowerTitle.contains('art')) {
      return Icons.museum;
    } else if (lowerTitle.contains('shopping') ||
        lowerTitle.contains('market') ||
        lowerTitle.contains('buy')) {
      return Icons.shopping_bag;
    } else if (lowerTitle.contains('temple') ||
        lowerTitle.contains('church') ||
        lowerTitle.contains('mosque')) {
      return Icons.temple_hindu;
    } else if (lowerTitle.contains('park') ||
        lowerTitle.contains('garden') ||
        lowerTitle.contains('nature')) {
      return Icons.park;
    } else if (lowerTitle.contains('photo') ||
        lowerTitle.contains('sunset') ||
        lowerTitle.contains('sunrise') ||
        lowerTitle.contains('view') ||
        lowerTitle.contains('camera')) {
      return Icons.camera_alt;
    } else if (lowerTitle.contains('transport') ||
        lowerTitle.contains('taxi') ||
        lowerTitle.contains('bus') ||
        lowerTitle.contains('train') ||
        lowerTitle.contains('flight')) {
      return Icons.directions;
    } else if (lowerTitle.contains('fort') ||
        lowerTitle.contains('palace') ||
        lowerTitle.contains('monument')) {
      return Icons.castle;
    } else if (lowerTitle.contains('show') ||
        lowerTitle.contains('entertainment') ||
        lowerTitle.contains('theater')) {
      return Icons.theater_comedy;
    } else {
      return Icons.place; // Default icon
    }
  }

  static List<ItineraryItem> _getFallbackItinerary(String destination) {
    return [
      ItineraryItem(
        time: '09:00 AM',
        title: 'City Sightseeing Tour',
        location: 'Main attractions in $destination',
        description: 'Guided tour of popular landmarks and historical sites',
        icon: Icons.tour,
      ),
      ItineraryItem(
        time: '12:30 PM',
        title: 'Local Cuisine Experience',
        location: 'Popular restaurant area',
        description: 'Try authentic local dishes and regional specialties',
        icon: Icons.restaurant,
      ),
      ItineraryItem(
        time: '03:00 PM',
        title: 'Cultural Heritage Site',
        location: 'Local museum or monument',
        description: 'Explore the rich history and culture of the region',
        icon: Icons.museum,
      ),
      ItineraryItem(
        time: '06:00 PM',
        title: 'Local Market Visit',
        location: 'Traditional market area',
        description: 'Shop for souvenirs and experience local lifestyle',
        icon: Icons.shopping_bag,
      ),
    ];
  }

  static bool get isConfigured => AIConfig.isConfigured;
}
