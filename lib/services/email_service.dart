import 'dart:convert';
import 'package:http/http.dart' as http;
import 'email_config.dart';

class EmailService {
  static const String _baseUrl = 'https://api.mailjet.com/v3.1';

  // Base64 encoded credentials for authentication
  static String get _credentials => base64Encode(
    utf8.encode('${EmailConfig.getApiKey()}:${EmailConfig.getSecretKey()}'),
  );

  /// Check if email service is properly configured
  static bool isConfigured() => EmailConfig.isConfigured();

  /// Send an SOS emergency email
  static Future<bool> sendSOSEmail({
    required String recipientEmail,
    required String recipientName,
    required String userLocation,
    required String userName,
    required String emergencyType,
  }) async {
    try {
      final emailData = {
        'Messages': [
          {
            'From': {
              'Email': EmailConfig.defaultSenderEmail,
              'Name': EmailConfig.emergencySenderName,
            },
            'To': [
              {'Email': recipientEmail, 'Name': recipientName},
            ],
            'Subject': '🚨 EMERGENCY ALERT - $userName needs help!',
            'HTMLPart': _buildSOSEmailTemplate(
              userName: userName,
              userLocation: userLocation,
              emergencyType: emergencyType,
            ),
            'TextPart':
                'EMERGENCY ALERT: $userName is in distress at $userLocation. Emergency type: $emergencyType. Please contact them immediately or local emergency services.',
          },
        ],
      };

      return await _sendEmail(emailData);
    } catch (e) {
      print('Error sending SOS email: $e');
      return false;
    }
  }

  /// Send trip sharing email
  static Future<bool> sendTripShareEmail({
    required String recipientEmail,
    required String recipientName,
    required String userName,
    required String tripDestination,
    required String tripDates,
    required String itinerary,
  }) async {
    try {
      final emailData = {
        'Messages': [
          {
            'From': {
              'Email': EmailConfig.defaultSenderEmail,
              'Name': EmailConfig.defaultSenderName,
            },
            'To': [
              {'Email': recipientEmail, 'Name': recipientName},
            ],
            'Subject':
                '✈️ Trip Shared - $userName is traveling to $tripDestination',
            'HTMLPart': _buildTripShareEmailTemplate(
              userName: userName,
              tripDestination: tripDestination,
              tripDates: tripDates,
              itinerary: itinerary,
            ),
            'TextPart':
                '$userName has shared their trip to $tripDestination with you. Dates: $tripDates. Itinerary: $itinerary',
          },
        ],
      };

      return await _sendEmail(emailData);
    } catch (e) {
      print('Error sending trip share email: $e');
      return false;
    }
  }

  /// Send safety alert email
  static Future<bool> sendSafetyAlertEmail({
    required String recipientEmail,
    required String recipientName,
    required String userName,
    required String alertMessage,
    required String userLocation,
  }) async {
    try {
      final emailData = {
        'Messages': [
          {
            'From': {
              'Email': EmailConfig.defaultSenderEmail,
              'Name': EmailConfig.safetySenderName,
            },
            'To': [
              {'Email': recipientEmail, 'Name': recipientName},
            ],
            'Subject': '⚠️ Safety Alert - $userName',
            'HTMLPart': _buildSafetyAlertEmailTemplate(
              userName: userName,
              alertMessage: alertMessage,
              userLocation: userLocation,
            ),
            'TextPart':
                'Safety Alert: $userName at $userLocation. $alertMessage',
          },
        ],
      };

      return await _sendEmail(emailData);
    } catch (e) {
      print('Error sending safety alert email: $e');
      return false;
    }
  }

  /// Generic method to send email via Mailjet API
  static Future<bool> _sendEmail(Map<String, dynamic> emailData) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/send'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Basic $_credentials',
        },
        body: json.encode(emailData),
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        print(
          'Email sent successfully: ${responseBody['Messages'][0]['Status']}',
        );
        return true;
      } else {
        print(
          'Failed to send email: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('HTTP Error: $e');
      return false;
    }
  }

  /// Build HTML template for SOS emergency email
  static String _buildSOSEmailTemplate({
    required String userName,
    required String userLocation,
    required String emergencyType,
  }) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Emergency Alert</title>
        <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; margin: 0; padding: 20px; background-color: #f4f4f4; }
            .container { max-width: 600px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
            .header { background: #dc3545; color: white; padding: 20px; text-align: center; border-radius: 10px 10px 0 0; margin: -20px -20px 20px -20px; }
            .alert-icon { font-size: 48px; margin-bottom: 10px; }
            .info-box { background: #f8f9fa; border-left: 4px solid #dc3545; padding: 15px; margin: 20px 0; }
            .location-link { display: inline-block; background: #007bff; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin: 10px 0; }
            .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <div class="alert-icon">🚨</div>
                <h1>EMERGENCY ALERT</h1>
                <p>This is an automated emergency notification from E-Yatra</p>
            </div>
            
            <div class="info-box">
                <h3>Emergency Details:</h3>
                <p><strong>Person:</strong> $userName</p>
                <p><strong>Emergency Type:</strong> $emergencyType</p>
                <p><strong>Location:</strong> $userLocation</p>
                <p><strong>Time:</strong> ${DateTime.now().toString()}</p>
            </div>
            
            <p>This person has triggered an emergency alert and may need immediate assistance. Please contact them directly or alert local emergency services if you cannot reach them.</p>
            
            <a href="https://maps.google.com/maps?q=$userLocation" class="location-link">📍 View Location on Maps</a>
            
            <div class="info-box">
                <h4>What to do:</h4>
                <ul>
                    <li>Try to contact $userName immediately</li>
                    <li>If you cannot reach them, contact local emergency services</li>
                    <li>Share this location with authorities if needed</li>
                </ul>
            </div>
            
            <div class="footer">
                <p>This message was sent automatically by the E-Yatra Safety System</p>
                <p>Please do not reply to this email</p>
            </div>
        </div>
    </body>
    </html>
    ''';
  }

  /// Build HTML template for trip sharing email
  static String _buildTripShareEmailTemplate({
    required String userName,
    required String tripDestination,
    required String tripDates,
    required String itinerary,
  }) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Trip Shared</title>
        <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; margin: 0; padding: 20px; background-color: #f4f4f4; }
            .container { max-width: 600px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
            .header { background: #007bff; color: white; padding: 20px; text-align: center; border-radius: 10px 10px 0 0; margin: -20px -20px 20px -20px; }
            .trip-icon { font-size: 48px; margin-bottom: 10px; }
            .info-box { background: #f8f9fa; border-left: 4px solid #007bff; padding: 15px; margin: 20px 0; }
            .itinerary { background: #fff; border: 1px solid #dee2e6; border-radius: 5px; padding: 15px; margin: 15px 0; }
            .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <div class="trip-icon">✈️</div>
                <h1>Trip Shared</h1>
                <p>$userName has shared their travel plans with you</p>
            </div>
            
            <div class="info-box">
                <h3>Trip Details:</h3>
                <p><strong>Traveler:</strong> $userName</p>
                <p><strong>Destination:</strong> $tripDestination</p>
                <p><strong>Dates:</strong> $tripDates</p>
            </div>
            
            <div class="itinerary">
                <h4>📋 Itinerary:</h4>
                <p>$itinerary</p>
            </div>
            
            <p>Stay connected with $userName during their trip for safety and updates!</p>
            
            <div class="footer">
                <p>Shared via E-Yatra - Your Smart Travel Companion</p>
                <p>Please do not reply to this email</p>
            </div>
        </div>
    </body>
    </html>
    ''';
  }

  /// Build HTML template for safety alert email
  static String _buildSafetyAlertEmailTemplate({
    required String userName,
    required String alertMessage,
    required String userLocation,
  }) {
    return '''
    <!DOCTYPE html>
    <html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Safety Alert</title>
        <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; margin: 0; padding: 20px; background-color: #f4f4f4; }
            .container { max-width: 600px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
            .header { background: #ffc107; color: #212529; padding: 20px; text-align: center; border-radius: 10px 10px 0 0; margin: -20px -20px 20px -20px; }
            .alert-icon { font-size: 48px; margin-bottom: 10px; }
            .info-box { background: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 20px 0; }
            .location-link { display: inline-block; background: #007bff; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px; margin: 10px 0; }
            .footer { text-align: center; margin-top: 30px; color: #666; font-size: 12px; }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <div class="alert-icon">⚠️</div>
                <h1>Safety Alert</h1>
                <p>Safety notification from E-Yatra</p>
            </div>
            
            <div class="info-box">
                <h3>Alert Details:</h3>
                <p><strong>Person:</strong> $userName</p>
                <p><strong>Location:</strong> $userLocation</p>
                <p><strong>Time:</strong> ${DateTime.now().toString()}</p>
            </div>
            
            <div class="info-box">
                <h4>Alert Message:</h4>
                <p>$alertMessage</p>
            </div>
            
            <a href="https://maps.google.com/maps?q=$userLocation" class="location-link">📍 View Location on Maps</a>
            
            <div class="footer">
                <p>This message was sent automatically by the E-Yatra Safety System</p>
                <p>Please do not reply to this email</p>
            </div>
        </div>
    </body>
    </html>
    ''';
  }
}
