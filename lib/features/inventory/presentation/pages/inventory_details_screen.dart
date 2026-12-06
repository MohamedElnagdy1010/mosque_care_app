import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/widgets/auth_guard.dart';
import '../../data/repositories/inventory_repository.dart';
import '../cubit/inventory_details_cubit.dart';
import '../widgets/inventory_load_error.dart';
import '../widgets/inventory_record_details.dart';

class InventoryDetailsScreen extends StatelessWidget {
  const InventoryDetailsScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      builder: (context) => BlocProvider(
        create: (context) => InventoryDetailsCubit(
          InventoryRepository(context.read<ApiClient>()),
          id,
        )..load(),
        child: Scaffold(
          appBar: AppBar(title: Text('توثيق رقم #$id'), centerTitle: true),
          body: SafeArea(
            child: BlocBuilder<InventoryDetailsCubit, InventoryDetailsState>(
              builder: (context, state) => switch (state) {
                InventoryDetailsLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                InventoryDetailsLoaded(:final record) => InventoryRecordDetails(
                  record: record,
                ),
                InventoryDetailsFailed(:final message) => InventoryLoadError(
                  message: message,
                  onRetry: context.read<InventoryDetailsCubit>().load,
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
