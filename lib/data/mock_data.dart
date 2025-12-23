import '../models/template.dart';
import '../models/message_log.dart';

/// Mock data repository for development and testing
class MockData {
  static const String merchantId = 'merchant_001';
  static const String merchantName = 'Spotted Cafe';

  /// Sample WhatsApp message templates
  static List<Template> get templates => [
    Template(
      id: 'tpl_001',
      name: 'order_confirmation',
      type: 'text',
      status: 'approved',
      body:
          'Hi {{1}}! Your order #{{2}} has been confirmed. Expected delivery: {{3}}. Thank you for choosing us! 🎉',
      footer: 'Reply STOP to unsubscribe',
      merchantId: merchantId,
      createdBy: 'Merchant',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      lastUsed: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    Template(
      id: 'tpl_002',
      name: 'payment_reminder',
      type: 'text',
      status: 'approved',
      body:
          'Hello {{1}}, this is a friendly reminder that your payment of ₹{{2}} is due on {{3}}. Please complete the payment to avoid any service interruption.',
      footer: 'Contact us for any queries',
      merchantId: merchantId,
      createdBy: 'Merchant',
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
      lastUsed: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Template(
      id: 'tpl_003',
      name: 'delivery_update',
      type: 'text',
      status: 'approved',
      body:
          'Great news, {{1}}! 🚚 Your order is out for delivery. Track it here: {{2}}',
      merchantId: merchantId,
      createdBy: 'Admin',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      lastUsed: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    Template(
      id: 'tpl_004',
      name: 'welcome_message',
      type: 'text',
      status: 'approved',
      body:
          'Welcome to {{1}}, {{2}}! 🎊 We\'re excited to have you. Use code WELCOME10 for 10% off your first order!',
      footer: 'Valid for 7 days',
      buttons: ['Shop Now', 'View Menu'],
      merchantId: merchantId,
      createdBy: 'Merchant',
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      lastUsed: DateTime.now().subtract(const Duration(hours: 12)),
    ),
    Template(
      id: 'tpl_005',
      name: 'feedback_request',
      type: 'interactive',
      status: 'pending',
      body:
          'Hi {{1}}! How was your recent experience with us? Your feedback helps us improve. Rate us: {{2}}',
      buttons: ['⭐ Excellent', '👍 Good', '👎 Needs Improvement'],
      merchantId: merchantId,
      createdBy: 'Merchant',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Template(
      id: 'tpl_006',
      name: 'promotional_offer',
      type: 'media',
      status: 'rejected',
      body:
          '🔥 FLASH SALE! Get up to 50% off on all items. Use code: {{1}}. Hurry, offer ends {{2}}!',
      footer: 'T&C apply',
      merchantId: merchantId,
      createdBy: 'Merchant',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Template(
      id: 'tpl_007',
      name: 'appointment_reminder',
      type: 'text',
      status: 'approved',
      body:
          'Reminder: {{1}}, you have an appointment scheduled for {{2}} at {{3}}. Please arrive 10 minutes early.',
      merchantId: merchantId,
      createdBy: 'Admin',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      lastUsed: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  /// Generate sample message logs with various statuses
  static List<MessageLog> get messageLogs {
    final now = DateTime.now();
    final customers = [
      {'number': '+91 98765 43210', 'name': 'Rahul Sharma'},
      {'number': '+91 87654 32109', 'name': 'Priya Patel'},
      {'number': '+91 76543 21098', 'name': 'Amit Kumar'},
      {'number': '+91 65432 10987', 'name': 'Sneha Reddy'},
      {'number': '+91 54321 09876', 'name': 'Vikram Singh'},
      {'number': '+91 43210 98765', 'name': 'Anita Desai'},
      {'number': '+91 32109 87654', 'name': 'Rajesh Gupta'},
      {'number': '+91 21098 76543', 'name': 'Meera Iyer'},
    ];

    final templateNames = [
      'order_confirmation',
      'payment_reminder',
      'delivery_update',
      'welcome_message',
      'appointment_reminder',
    ];

    final statuses = ['sent', 'delivered', 'read', 'failed'];
    final statusWeights = [15, 25, 50, 10]; // Percentage distribution

    List<MessageLog> logs = [];

    for (int i = 0; i < 50; i++) {
      final customer = customers[i % customers.length];
      final template = templateNames[i % templateNames.length];

      // Weighted random status
      int random = (i * 17 + 7) % 100;
      String status;
      if (random < statusWeights[0]) {
        status = statuses[0];
      } else if (random < statusWeights[0] + statusWeights[1]) {
        status = statuses[1];
      } else if (random <
          statusWeights[0] + statusWeights[1] + statusWeights[2]) {
        status = statuses[2];
      } else {
        status = statuses[3];
      }

      String? errorCode;
      String? errorMessage;
      if (status == 'failed') {
        final errors = [
          {'code': '131026', 'message': 'Message undeliverable'},
          {'code': '131047', 'message': 'Re-engagement message required'},
          {'code': '131051', 'message': 'Invalid recipient'},
          {'code': '132000', 'message': 'Template not found'},
        ];
        final error = errors[i % errors.length];
        errorCode = error['code'];
        errorMessage = error['message'];
      }

      logs.add(
        MessageLog(
          id: 'msg_${(1000 + i).toString()}',
          merchantId: merchantId,
          customerNumber: customer['number']!,
          customerName: customer['name']!,
          templateName: template,
          status: status,
          errorCode: errorCode,
          errorMessage: errorMessage,
          timestamp: now.subtract(
            Duration(hours: i * 3, minutes: (i * 17) % 60),
          ),
          sentBy: i % 5 == 0 ? 'Admin' : 'Merchant',
        ),
      );
    }

    return logs;
  }

  /// Dashboard statistics
  static Map<String, int> get dashboardStats {
    final logs = messageLogs;
    return {
      'total': logs.length,
      'sent': logs.where((l) => l.status == 'sent').length,
      'delivered': logs.where((l) => l.status == 'delivered').length,
      'read': logs.where((l) => l.status == 'read').length,
      'failed': logs.where((l) => l.status == 'failed').length,
    };
  }

  /// Message volume data for charts (last 7 days)
  static List<Map<String, dynamic>> get messageVolumeData {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final dayName = [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ][date.weekday - 1];

      // Generate somewhat realistic data
      final baseVolume = 15 + (index * 3);
      return {
        'day': dayName,
        'date': date,
        'sent': baseVolume + (index % 3) * 5,
        'delivered': baseVolume + (index % 3) * 4,
        'read': baseVolume - 5 + (index % 2) * 3,
        'failed': 2 + (index % 3),
      };
    });
  }
}
