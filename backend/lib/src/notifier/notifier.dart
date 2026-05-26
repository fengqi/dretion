abstract class Notifier {
  Future<void> send(String title, String message, Map<String, dynamic> config);
}
