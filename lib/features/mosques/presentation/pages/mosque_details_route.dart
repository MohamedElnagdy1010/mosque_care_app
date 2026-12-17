import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../home/presentation/models/user_role.dart';
import '../../data/repositories/mosque_needs_repository.dart';
import '../../data/repositories/remote_mosque_repository.dart';
import '../cubit/mosque_details/mosque_details_cubit.dart';
import '../cubit/mosque_details/mosque_details_state.dart';
import '../cubit/mosque_needs/mosque_needs_cubit.dart';
import '../models/mosque_permissions.dart';
import '../widgets/mosque_details_skeleton.dart';
import 'mosque_details_screen.dart';

MaterialPageRoute<void> mosqueDetailsRoute({
  required String mosqueId,
  required UserRole role,
}) {
  return MaterialPageRoute<void>(
    builder: (context) {
      final auth = context.read<AuthCubit>().state;
      final routeRole =
          role == UserRole.authenticatedUser &&
              auth.status == AuthStatus.authenticated &&
              auth.user != null
          ? UserRole.authenticatedUser
          : UserRole.visitor;
      final api = context.read<ApiClient>();
      return MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                MosqueDetailsCubit(RemoteMosqueRepository(api))
                  ..loadMosque(mosqueId),
          ),
          if (MosquePermissions.canViewNeedDetails(routeRole))
            BlocProvider(
              create: (_) =>
                  MosqueNeedsCubit(MosqueNeedsRepository(api))
                    ..loadNeeds(mosqueId),
            ),
        ],
        child: BlocBuilder<MosqueDetailsCubit, MosqueDetailsState>(
          builder: (context, state) {
            if (state is MosqueDetailsLoaded) {
              final mosque = state.mosque;
              return MosqueDetailsScreen(
                mosqueId: mosque.id,
                name: mosque.name,
                neighborhood: mosque.neighborhood,
                locationUrl: mosque.locationUrl,
                role: routeRole,
                mosque: mosque,
              );
            }
            if (state is MosqueDetailsError) {
              const background = KhademColors.background;
              return Scaffold(
                backgroundColor: background,
                appBar: AppBar(
                  title: const Text('تفاصيل المسجد'),
                  backgroundColor: background,
                ),
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => context
                            .read<MosqueDetailsCubit>()
                            .loadMosque(mosqueId),
                        icon: const Icon(Icons.refresh),
                        label: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const MosqueDetailsSkeleton();
          },
        ),
      );
    },
  );
}
