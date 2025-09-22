import 'package:workmanager/workmanager.dart';
import 'notification_service.dart';
import 'package:timezone/timezone.dart' as tz;
import 'dart:convert';

const String dailyTask = 'dailyExpiryCheck';

class WorkManagerService {
  static void init() {
    Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    Workmanager().registerPeriodicTask('dailyTaskId', dailyTask, frequency: const Duration(hours:24));
  }

  // Helper to schedule reminders for a single item (called from app logic)
  static Future<void> scheduleRemindersForItem(Map<String, dynamic> item, {Map<String, dynamic>? config}) async {
    // config may include: remindHalf=true, remindTwoThirds=true, remind7=true, remind1=true, remindMorning=true, dndStart=22, dndEnd=7
    final notifier = NotificationService();
    await notifier.init();

    final id = item['id'] as String;
    final name = item['name'] as String;
    final expireAt = DateTime.parse(item['expireAt'] as String);
    final addedAt = DateTime.parse(item['addedAt'] as String);
    final totalDays = expireAt.difference(addedAt).inDays;

    // default config
    final cfg = {
      'remindHalf': true,
      'remindTwoThirds': true,
      'remind7': true,
      'remind1': true,
      'remindMorning': true,
      'dndStart': 22,
      'dndEnd': 7,
      'morningHour': 8,
    };
    if (config != null) cfg.addAll(config.cast<String, Object>());

    // utility: check DND
    bool inDnd(DateTime t){
      final s = cfg['dndStart'] as int;
      final e = cfg['dndEnd'] as int;
      final h = t.toLocal().hour;
      if (s < e) return h >= s && h < e;
      return h >= s || h < e; // overnight
    }

    // compute times
    List<DateTime> times = [];
    if ((cfg['remindHalf'] as bool) && totalDays > 0) {
      final d = addedAt.add(Duration(days: (totalDays / 2).floor()));
      times.add(d);
    }
    if ((cfg['remindTwoThirds'] as bool) && totalDays > 0) {
      final d = addedAt.add(Duration(days: ((totalDays * 2 / 3).floor())));
      times.add(d);
    }
    if (cfg['remind7'] as bool) {
      times.add(expireAt.subtract(const Duration(days: 7)));
    }
    if (cfg['remind1'] as bool) {
      times.add(expireAt.subtract(const Duration(days: 1)));
    }
    if (cfg['remindMorning'] as bool) {
      final morning = DateTime(expireAt.year, expireAt.month, expireAt.day, cfg['morningHour'] as int);
      times.add(morning);
    }

    // deduplicate and schedule respecting DND (if time in DND, push to end of DND)
    final uniq = <DateTime>{};
    for(final t in times){
      var tt = t;
      if(inDnd(tt)){
        // push to end of DND (e.g., 7:00)
        final e = cfg['dndEnd'] as int;
        tt = DateTime(tt.year, tt.month, tt.day, e, 0);
      }
      uniq.add(tt);
    }

    for(final t in uniq){
      final title = '【临期提醒】\$name 将于 \${expireAt.toLocal().toIso8601String().split("T").first} 到期';
      await notifier.schedule(id + '_' + t.toIso8601String(), '临期提醒', title, t);
    }
  }
}

void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // Background task entrypoint.
    // Typical steps:
    // 1. open realm
    // 2. fetch items that are not expired
    // 3. schedule notifications for each item using scheduleRemindersForItem
    try {
      final ns = NotificationService();
      await ns.init();
    } catch(e){
      // ignore
    }
    return Future.value(true);
  });
}