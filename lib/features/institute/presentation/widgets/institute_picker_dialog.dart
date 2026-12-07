import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entity/institute_entity.dart';

Future<void> showInstitutePickerDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.navy.withValues(alpha: 0.22),
    builder: (_) => const InstitutePickerDialog(),
  );
}

class InstitutePickerDialog extends ConsumerWidget {
  const InstitutePickerDialog({super.key});

  void _handleSelect(
    WidgetRef ref,
    BuildContext context,
    InstituteEntity institute,
  ) {
    ref.read(instituteScopeProvider.notifier).selectInstitute(institute);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(instituteScopeProvider).valueOrNull;
    final institutes = scope?.institutes ?? const <InstituteEntity>[];
    final selectedId = scope?.selectedInstituteId;

    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InstitutePickerHeader(onClose: () => Navigator.of(context).pop()),
            const Divider(height: 1, thickness: 1, color: AppColors.divider),
            Flexible(
              child: institutes.isEmpty
                  ? const _EmptyInstituteList()
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
                      itemCount: institutes.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 2),
                      itemBuilder: (context, index) {
                        final institute = institutes[index];

                        return _InstituteOption(
                          institute: institute,
                          selected: institute.instituteId == selectedId,
                          onTap: () => _handleSelect(ref, context, institute),
                        );
                      },
                    ),
            ),
            if (scope != null && !scope.instituteDirectoryAvailable)
              const _InstituteDirectoryNote(),
          ],
        ),
      ),
    );
  }
}

class _InstitutePickerHeader extends StatelessWidget {
  const _InstitutePickerHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Switch institute',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Choose which institute to manage.',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: AppColors.muted,
            ),
            splashRadius: 18,
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }
}

class _InstituteOption extends StatelessWidget {
  const _InstituteOption({
    required this.institute,
    required this.selected,
    required this.onTap,
  });

  final InstituteEntity institute;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.transperant,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Icon(
                Icons.account_balance_outlined,
                size: 16,
                color: selected ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      institute.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: selected ? AppColors.primary : AppColors.navy,
                      ),
                    ),
                    if (institute.instituteId.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        institute.instituteId,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyInstituteList extends StatelessWidget {
  const _EmptyInstituteList();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_balance_outlined,
            size: 26,
            color: AppColors.muted,
          ),
          SizedBox(height: 10),
          Text(
            'No institutes available',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstituteDirectoryNote extends StatelessWidget {
  const _InstituteDirectoryNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 14,
            color: AppColors.warning,
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Some institutes aren’t listed because they aren’t visible to '
              'your account. Your database admin can grant read access to the '
              'institute table.',
              style: TextStyle(
                fontSize: 10,
                height: 1.3,
                fontWeight: FontWeight.w500,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
