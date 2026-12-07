class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.status,
    required this.title,
    required this.reference,
    required this.details,
  });

  final String id;
  final String status;
  final String title;
  final String reference;
  final String details;
}

class NotificationRepo {
  Future<List<NotificationItem>> getNotifications() async {
    return const [
      NotificationItem(
        id: 'tender-reminder',
        status: 'Unread',
        title: 'Tender response reminder',
        reference: 'TND-20031',
        details: 'server-generated reminder • source timestamp/time zone',
      ),
      NotificationItem(
        id: 'pod-status',
        status: 'Read',
        title: 'POD status update',
        reference: 'SHP-100245',
        details: 'permitted related status • source timestamp/time zone',
      ),
    ];
  }

  Future<void> refreshNotifications() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
