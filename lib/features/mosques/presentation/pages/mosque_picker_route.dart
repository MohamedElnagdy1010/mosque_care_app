import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../home/presentation/models/user_role.dart';
import '../../data/repositories/remote_mosque_repository.dart';
import '../../domain/entities/mosque.dart';
import '../cubit/mosques/mosques_cubit.dart';
import 'mosques_screen.dart';

Future<Mosque?> pickMosque(BuildContext context) {
  final apiClient = context.read<ApiClient>();
  return Navigator.of(context).push<Mosque>(
    MaterialPageRoute<Mosque>(
      builder: (_) => BlocProvider(
        create: (_) =>
            MosquesCubit(RemoteMosqueRepository(apiClient))..loadMosques(),
        child: const MosquesScreen(
          role: UserRole.authenticatedUser,
          selectionMode: true,
        ),
      ),
    ),
  );
}
