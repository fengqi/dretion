import 'package:cron/cron.dart';

class AppScheduler {
  final Cron _cron = Cron();
  ScheduledTask? _task;

  void start(Duration interval, Future<void> Function() onTick) {
    final minutes = interval.inMinutes;
    _task = _cron.schedule(Schedule.parse('*/$minutes * * * *'), onTick);
  }

  Future<void> stop() async {
    await _task?.cancel();
  }
}
