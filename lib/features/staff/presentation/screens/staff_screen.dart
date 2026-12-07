import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../controller/staff_state.dart';
import '../widgets/add_faculty_dialog/add_faculty_dialog.dart';
import '../widgets/faculty_table/faculty_table.dart';
import '../widgets/filter_bar.dart';
import '../widgets/page_header.dart';

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staffAsync = ref.watch(staffControllerProvider);
    final controller = ref.read(staffControllerProvider.notifier);
    final staffState = staffAsync.valueOrNull;
    final instituteName = ref
        .watch(instituteScopeProvider)
        .valueOrNull
        ?.selectedInstitute
        ?.displayName;

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(onAddFaculty: () => showAddFacultyDialog(context)),
              const SizedBox(height: 22),
              FilterBar(
                searchQuery: staffState?.searchQuery ?? '',
                department: staffState?.department ?? allDepartmentsLabel,
                status: staffState?.status ?? allStatusesLabel,
                departmentOptions:
                    staffState?.departmentOptions ??
                    const [allDepartmentsLabel],
                statusOptions: staffStatusOptions,
                onSearchChanged: controller.updateSearchQuery,
                onDepartmentChanged: controller.updateDepartment,
                onStatusChanged: controller.updateStatus,
                totalRecords: staffState?.visibleMembers.length ?? 0,
              ),
              const SizedBox(height: 18),
              staffAsync.when(
                data: (data) {
                  if (data.members.isEmpty) {
                    return _NoStaffInInstitute(instituteName: instituteName);
                  }

                  return FacultyTable(members: data.visibleMembers);
                },
                loading: () => const _StaffLoading(),
                error: (error, _) => _StaffLoadError(
                  message: error.toString(),
                  onRetry: controller.refreshStaff,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoStaffInInstitute extends StatelessWidget {
  const _NoStaffInInstitute({this.instituteName});

  final String? instituteName;

  @override
  Widget build(BuildContext context) {
    final name = instituteName?.trim();
    final hasName = name != null && name.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.groups_outlined, size: 30, color: AppColors.muted),
            const SizedBox(height: 10),
            Text(
              hasName ? 'No staff in $name yet' : 'No staff created',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasName
                  ? 'This institute has no members. Add faculty to see them here.'
                  : 'Add faculty to see them here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StaffLoading extends StatelessWidget {
  const _StaffLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _StaffLoadError extends StatelessWidget {
  const _StaffLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 30,
            color: AppColors.danger,
          ),
          const SizedBox(height: 10),
          const Text(
            'Failed to load staff',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
