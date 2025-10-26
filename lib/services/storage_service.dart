import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/event_model.dart';

class StorageService {
  static Future<String> _getLocalPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  static Future<File> _getLocalFile() async {
    final path = await _getLocalPath();
    return File('$path/events.json');
  }

  static Future<List<Event>> loadEvents() async {
    try {
      final file = await _getLocalFile();

      if (!await file.exists()) {
        return [];
      }

      final contents = await file.readAsString();
      final List<dynamic> jsonData = jsonDecode(contents);
      return jsonData.map((e) => Event.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<void> saveEvents(List<Event> events) async {
    final file = await _getLocalFile();
    final jsonString = jsonEncode(events.map((e) => e.toJson()).toList());
    await file.writeAsString(jsonString);
  }
}
