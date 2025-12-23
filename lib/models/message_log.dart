/// Message log model for tracking WhatsApp message delivery status
class MessageLog {
  final String id;
  final String merchantId;
  final String customerNumber;
  final String customerName;
  final String templateName;
  final String status; // sent, delivered, read, failed
  final String? errorCode;
  final String? errorMessage;
  final DateTime timestamp;
  final String sentBy;

  const MessageLog({
    required this.id,
    required this.merchantId,
    required this.customerNumber,
    required this.customerName,
    required this.templateName,
    required this.status,
    this.errorCode,
    this.errorMessage,
    required this.timestamp,
    required this.sentBy,
  });

  MessageLog copyWith({
    String? id,
    String? merchantId,
    String? customerNumber,
    String? customerName,
    String? templateName,
    String? status,
    String? errorCode,
    String? errorMessage,
    DateTime? timestamp,
    String? sentBy,
  }) {
    return MessageLog(
      id: id ?? this.id,
      merchantId: merchantId ?? this.merchantId,
      customerNumber: customerNumber ?? this.customerNumber,
      customerName: customerName ?? this.customerName,
      templateName: templateName ?? this.templateName,
      status: status ?? this.status,
      errorCode: errorCode ?? this.errorCode,
      errorMessage: errorMessage ?? this.errorMessage,
      timestamp: timestamp ?? this.timestamp,
      sentBy: sentBy ?? this.sentBy,
    );
  }

  /// Check if the message delivery failed
  bool get isFailed => status == 'failed';

  /// Check if the message was read
  bool get isRead => status == 'read';

  /// Check if the message was delivered
  bool get isDelivered => status == 'delivered' || status == 'read';
}
