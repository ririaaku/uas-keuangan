import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/transaction_model.dart';
import '../utils/formatters.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static final ValueNotifier<List<AppNotification>> notificationsNotifier =
      ValueNotifier<List<AppNotification>>([]);

  static bool _initialized = false;
  static int _nextNotificationId = 1;

  static int get unreadCount =>
      notificationsNotifier.value.where((item) => !item.isRead).length;

  static Future<void> init() async {
    if (_initialized || kIsWeb) return;

    try {
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const linuxSettings =
          LinuxInitializationSettings(defaultActionName: 'Buka MyMoney');
      const windowsSettings = WindowsInitializationSettings(
        appName: 'MyMoney',
        appUserModelId: 'com.example.keuangan.mymoney',
        guid: 'e8f9a1b2-3c4d-4e5f-8a9b-0c1d2e3f4a5b',
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
        linux: linuxSettings,
        windows: windowsSettings,
      );

      await _plugin.initialize(settings: settings);

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
    } catch (_) {
      // Abaikan kegagalan inisialisasi plugin pada environment test/non-native.
      _initialized = false;
    }
  }

  static Future<void> notifyActivity({
    required String title,
    required String body,
  }) async {
    final notification = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      timestamp: DateTime.now(),
    );

    notificationsNotifier.value = [
      notification,
      ...notificationsNotifier.value,
    ];

    if (!_initialized || kIsWeb) return;

    try {
      const androidDetails = AndroidNotificationDetails(
        'mymoney_activity_channel',
        'Aktivitas Keuangan',
        channelDescription:
            'Notifikasi setiap ada aktivitas pencatatan keuangan di MyMoney',
        importance: Importance.high,
        priority: Priority.high,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        linux: LinuxNotificationDetails(),
        windows: WindowsNotificationDetails(),
      );

      await _plugin.show(
        id: _nextNotificationId++,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {
      // Tetap simpan notifikasi di dalam aplikasi jika OS notification gagal.
    }
  }

  static Future<void> notifyTransactionAdded(TransactionModel item) async {
    final isSavings = item.category.toLowerCase().contains('tabungan') ||
        item.note.toLowerCase().contains('tabungan');

    if (isSavings) {
      await notifyActivity(
        title: 'Uang Tabungan Tercatat',
        body:
            'Tabungan sebesar ${rupiah.format(item.amount)} berhasil dicatat.',
      );
      return;
    }

    if (item.isIncome) {
      await notifyActivity(
        title: 'Pemasukan Tercatat',
        body:
            'Pemasukan ${item.category} sebesar ${rupiah.format(item.amount)} berhasil dicatat.',
      );
      return;
    }

    await notifyActivity(
      title: 'Pengeluaran Tercatat',
      body:
          'Pengeluaran ${item.category} sebesar ${rupiah.format(item.amount)} berhasil dicatat.',
    );
  }

  static Future<void> notifyTransactionUpdated(TransactionModel item) async {
    await notifyActivity(
      title: 'Transaksi Diperbarui',
      body:
          'Transaksi ${item.category} sebesar ${rupiah.format(item.amount)} telah diperbarui.',
    );
  }

  static Future<void> notifyTransactionDeleted(TransactionModel item) async {
    await notifyActivity(
      title: 'Transaksi Dihapus',
      body:
          'Transaksi ${item.category} sebesar ${rupiah.format(item.amount)} telah dihapus.',
    );
  }

  static void markAllAsRead() {
    notificationsNotifier.value = notificationsNotifier.value
        .map((item) => item.copyWith(isRead: true))
        .toList();
  }

  static void clearAll() {
    notificationsNotifier.value = [];
  }
}
