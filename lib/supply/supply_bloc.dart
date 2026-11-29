import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vat_invoice_application/services/api.dart';
import 'package:vat_invoice_application/supply/supply_event.dart';
import 'package:vat_invoice_application/supply/supply_state.dart';

class SupplierBloc extends Bloc<SupplierEvent, SupplierState> {
  final ApiService apiService;
  SupplierBloc(this.apiService) : super(SupplierInitial()) {
    on<FetchSuppliers>((event, emit) async {
      emit(SupplierLoading());
      try {
        final suppliers = await apiService.fetchSuppliers();
        if (suppliers.isEmpty) {
          
          emit(SupplierError('No suppliers found'));
        } else {
          emit(SupplierLoaded(suppliers));
        }
      } catch (e) {
        emit(SupplierError(e.toString()));
      }
    });
  }
}