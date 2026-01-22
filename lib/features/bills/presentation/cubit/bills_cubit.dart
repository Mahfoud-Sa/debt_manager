import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:abdoon/features/bills/data/models/bill_model.dart';
import 'package:abdoon/features/bills/domain/repositories/bill_repository.dart';

abstract class BillsState extends Equatable {
  const BillsState();

  @override
  List<Object?> get props => [];
}

class BillsInitial extends BillsState {}

class BillsLoading extends BillsState {}

class BillsLoaded extends BillsState {
  final List<Bill> bills;
  final List<Bill> filteredBills;
  final String searchQuery;
  final BillType? filterType;

  const BillsLoaded({
    required this.bills,
    this.filteredBills = const [],
    this.searchQuery = '',
    this.filterType,
  });

  @override
  List<Object?> get props => [bills, filteredBills, searchQuery, filterType];

  BillsLoaded copyWith({
    List<Bill>? bills,
    List<Bill>? filteredBills,
    String? searchQuery,
    BillType? filterType,
  }) {
    return BillsLoaded(
      bills: bills ?? this.bills,
      filteredBills: filteredBills ?? this.filteredBills,
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: filterType ?? this.filterType,
    );
  }
}

class BillsError extends BillsState {
  final String message;

  const BillsError(this.message);

  @override
  List<Object?> get props => [message];
}

class BillsCubit extends Cubit<BillsState> {
  final BillRepository _repository;

  BillsCubit(this._repository) : super(BillsInitial());

  Future<void> loadBills() async {
    emit(BillsLoading());
    try {
      final bills = await _repository.getBills();
      emit(BillsLoaded(bills: bills, filteredBills: bills));
    } catch (e) {
      emit(BillsError(e.toString()));
    }
  }

  Future<void> createBill(Bill bill) async {
    try {
      await _repository.createBill(bill);
      loadBills();
    } catch (e) {
      emit(BillsError(e.toString()));
    }
  }

  void searchBills(String query) {
    if (state is BillsLoaded) {
      final currentState = state as BillsLoaded;
      final filtered = _applyFilters(
        currentState.bills,
        query,
        currentState.filterType,
      );
      emit(currentState.copyWith(searchQuery: query, filteredBills: filtered));
    }
  }

  void filterByType(BillType? type) {
    if (state is BillsLoaded) {
      final currentState = state as BillsLoaded;
      final filtered = _applyFilters(
        currentState.bills,
        currentState.searchQuery,
        type,
      );
      emit(currentState.copyWith(filterType: type, filteredBills: filtered));
    }
  }

  List<Bill> _applyFilters(List<Bill> bills, String query, BillType? type) {
    return bills.where((bill) {
      final matchesQuery = bill.name.toLowerCase().contains(
        query.toLowerCase(),
      );
      final matchesType = type == null || bill.type == type;
      return matchesQuery && matchesType;
    }).toList();
  }
}
