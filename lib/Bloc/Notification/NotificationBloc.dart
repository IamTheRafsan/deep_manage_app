import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/NotificationRepository.dart';
import 'NotificationEvent.dart';
import 'NotificationState.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository notificationRepository;

  NotificationBloc({required this.notificationRepository}) : super(NotificationInitial()) {
    on<LoadNotifications>((event, emit) async {
      emit(NotificationLoading());
      try {
        final notifications = await notificationRepository.getNotifications();
        final filtered = notifications.where((n) => !n.deleted).toList();
        emit(NotificationLoaded(filtered));
      } catch (e) {
        emit(NotificationError(e.toString()));
      }
    });

    on<CreateNotification>((event, emit) async {
      emit(NotificationLoading());
      try {
        await notificationRepository.addNotification(event.data);
        emit(NotificationCreated());
      } catch (e) {
        emit(NotificationError(e.toString()));
      }
    });
  }
}
