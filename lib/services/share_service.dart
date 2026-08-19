import 'package:share_plus/share_plus.dart';
import '../models/event_model.dart';

class ShareService {
  Future<void> shareEvent(EventModel event) async {
    final String text = '''
🎉 ${event.title}

📅 ${event.date}

📍 ${event.venue}

${event.description}

Download Eventify App and register now!

https://eventify.app
''';

    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: event.title,
      ),
    );
  }
}