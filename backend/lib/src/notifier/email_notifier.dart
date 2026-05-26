import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart';

import 'notifier.dart';

class EmailNotifier implements Notifier {
  @override
  Future<void> send(String title, String message, Map<String, dynamic> config) async {
    final host = config['smtp_host'] as String?;
    final port = config['smtp_port'] as int? ?? 587;
    final username = config['username'] as String?;
    final password = config['password'] as String?;
    final from = config['from'] as String?;
    final to = config['to'] as String?;
    final useSsl = config['smtp_use_ssl'] as bool? ?? false;

    if (host == null || username == null || password == null || from == null || to == null) {
      throw Exception('Email SMTP configuration incomplete');
    }

    final smtpServer = SmtpServer(host,
      port: port,
      username: username,
      password: password,
      ssl: useSsl,
    );
    final emailMessage = mailer.Message()
      ..from = mailer.Address(from)
      ..recipients.add(to)
      ..subject = title
      ..text = message;

    await mailer.send(emailMessage, smtpServer);
  }
}
