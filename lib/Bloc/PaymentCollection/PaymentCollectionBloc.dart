import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/PaymentCollectionRepository.dart';
import 'PaymentCollectionEvent.dart';
import 'PaymentCollectionState.dart';

class PaymentCollectionBloc
    extends Bloc<PaymentCollectionEvent, PaymentCollectionState> {
  final PaymentCollectionRepository paymentCollectionRepository;

  PaymentCollectionBloc({required this.paymentCollectionRepository})
      : super(PaymentCollectionInitial()) {
    on<LoadPaymentCollections>((event, emit) async {
      emit(PaymentCollectionLoading());
      try {
        final collections =
            await paymentCollectionRepository.getPaymentCollections();
        final filtered = collections.where((c) => !c.deleted).toList();
        emit(PaymentCollectionLoaded(filtered));
      } catch (e) {
        emit(PaymentCollectionError(e.toString()));
      }
    });

    on<LoadCollectionsBySale>((event, emit) async {
      emit(PaymentCollectionLoading());
      try {
        final collections =
            await paymentCollectionRepository.getCollectionsBySaleId(event.saleId);
        final filtered = collections.where((c) => !c.deleted).toList();
        emit(PaymentCollectionLoaded(filtered));
      } catch (e) {
        emit(PaymentCollectionError(e.toString()));
      }
    });

    on<CreatePaymentCollection>((event, emit) async {
      emit(PaymentCollectionLoading());
      try {
        await paymentCollectionRepository.addPaymentCollection(event.data);
        emit(PaymentCollectionCreated());
      } catch (e) {
        emit(PaymentCollectionError(e.toString()));
      }
    });

    on<DeletePaymentCollection>((event, emit) async {
      emit(PaymentCollectionLoading());
      try {
        await paymentCollectionRepository.deletePaymentCollection(event.id);
        emit(PaymentCollectionDeleted());
      } catch (e) {
        emit(PaymentCollectionError(e.toString()));
      }
    });
  }
}
