import 'package:url_launcher/url_launcher.dart';

class MapService {
  Future<void> openMap(String venue) async {
    // ✅ Encode venue name for URL
    final query = Uri.encodeComponent(venue);

    final Uri googleMaps = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$query",
    );

    try {
      if (await canLaunchUrl(googleMaps)) {
        await launchUrl(
          googleMaps,
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw Exception("Could not open Google Maps");
      }
    } catch (e) {
      throw Exception("Error opening Google Maps: $e");
    }
  }
}