part of 'notification_cubit.dart';

enum NotificationStatus { initial, loading, loaded, failure }

class NotificationState extends Equatable {
  const NotificationState({
    this.status = NotificationStatus.initial,
    this.items = const <AppNotice>[],
  });

  final NotificationStatus status;
  final List<AppNotice> items;

  int get unreadCount => items.where((n) => n.unread).length;

  NotificationState copyWith({
    NotificationStatus? status,
    List<AppNotice>? items,
  }) =>
      NotificationState(
        status: status ?? this.status,
        items: items ?? this.items,
      );

  @override
  List<Object?> get props => [status, items];
}
