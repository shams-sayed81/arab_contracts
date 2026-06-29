import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../signing/data/models/contract_signing_status.dart';
import '../../../signing/data/models/signature_model.dart';

class ContractModel {
  final String title;
  final String type; // 'rent' or 'services'
  final String country;
  final String referenceCode;
  final String date;
  final String status; // 'مكتمل' or 'مسودة'
  final Map<String, String> formData;
  final bool electronicSignature;
  final ContractSigningStatus signingStatus;
  final SignatureModel? firstPartySignature;
  final SignatureModel? secondPartySignature;

  const ContractModel({
    required this.title,
    required this.type,
    required this.country,
    required this.referenceCode,
    required this.date,
    required this.status,
    required this.formData,
    required this.electronicSignature,
    this.signingStatus = ContractSigningStatus.draft,
    this.firstPartySignature,
    this.secondPartySignature,
  });

  ContractModel copyWith({
    String? title,
    String? type,
    String? country,
    String? referenceCode,
    String? date,
    String? status,
    Map<String, String>? formData,
    bool? electronicSignature,
    ContractSigningStatus? signingStatus,
    SignatureModel? firstPartySignature,
    SignatureModel? secondPartySignature,
  }) {
    return ContractModel(
      title: title ?? this.title,
      type: type ?? this.type,
      country: country ?? this.country,
      referenceCode: referenceCode ?? this.referenceCode,
      date: date ?? this.date,
      status: status ?? this.status,
      formData: formData ?? this.formData,
      electronicSignature: electronicSignature ?? this.electronicSignature,
      signingStatus: signingStatus ?? this.signingStatus,
      firstPartySignature: firstPartySignature ?? this.firstPartySignature,
      secondPartySignature: secondPartySignature ?? this.secondPartySignature,
    );
  }
}

class ContractsState {
  final List<ContractModel> contracts;
  final List<ContractModel> filteredContracts;
  final String searchQuery;
  final String statusFilter; // 'جميع الحالات', 'مكتمل', 'مسودة'
  final String typeFilter; // 'جميع الأنواع', 'rent', 'services'

  const ContractsState({
    this.contracts = const [],
    this.filteredContracts = const [],
    this.searchQuery = '',
    this.statusFilter = 'جميع الحالات',
    this.typeFilter = 'جميع الأنواع',
  });

  ContractsState copyWith({
    List<ContractModel>? contracts,
    List<ContractModel>? filteredContracts,
    String? searchQuery,
    String? statusFilter,
    String? typeFilter,
  }) {
    return ContractsState(
      contracts: contracts ?? this.contracts,
      filteredContracts: filteredContracts ?? this.filteredContracts,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      typeFilter: typeFilter ?? this.typeFilter,
    );
  }
}

class ContractsCubit extends Cubit<ContractsState> {
  ContractsCubit() : super(const ContractsState());

  void addContract({
    required String title,
    required String type,
    required String country,
    required String referenceCode,
    required Map<String, String> formData,
    required bool electronicSignature,
  }) {
    final newContract = ContractModel(
      title: title.isEmpty ? 'عقد بدون عنوان' : title,
      type: type,
      country: country == 'EG' ? 'مصر' : country,
      referenceCode: referenceCode,
      date: DateTime.now().toString().substring(0, 10),
      status: 'مكتمل',
      formData: formData,
      electronicSignature: electronicSignature,
    );

    final updatedContracts = List<ContractModel>.from(state.contracts)..insert(0, newContract);
    emit(state.copyWith(contracts: updatedContracts));
    _applyFilters();
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
    _applyFilters();
  }

  void setStatusFilter(String filter) {
    emit(state.copyWith(statusFilter: filter));
    _applyFilters();
  }

  void setTypeFilter(String filter) {
    emit(state.copyWith(typeFilter: filter));
    _applyFilters();
  }

  void _applyFilters() {
    List<ContractModel> temp = List.from(state.contracts);

    // Search Query
    if (state.searchQuery.isNotEmpty) {
      temp = temp.where((c) => c.title.contains(state.searchQuery) || c.referenceCode.contains(state.searchQuery)).toList();
    }

    // Status Filter
    if (state.statusFilter != 'جميع الحالات') {
      temp = temp.where((c) => c.status == state.statusFilter).toList();
    }

    // Type Filter
    if (state.typeFilter != 'جميع الأنواع') {
      final String typeCode = state.typeFilter == 'إيجار سكني' ? 'rent' : 'services';
      temp = temp.where((c) => c.type == typeCode).toList();
    }

    emit(state.copyWith(filteredContracts: temp));
  }
}
