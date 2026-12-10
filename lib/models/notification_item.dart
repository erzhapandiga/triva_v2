enum NotificationCategory { info, promo, transaksi }

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.timeAgo,
    this.isUnread = true,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String message;
  final String timeAgo;
  final bool isUnread;

  NotificationItem copyWith({bool? isUnread}) {
    return NotificationItem(
      id: id,
      category: category,
      title: title,
      message: message,
      timeAgo: timeAgo,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
