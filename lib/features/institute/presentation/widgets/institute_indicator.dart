import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import 'institute_picker_dialog.dart';

class InstituteIndicator extends ConsumerWidget {
  const InstituteIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(instituteScopeProvider).valueOrNull;

    if (scope == null) return const SizedBox.shrink();

    final name = scope.selectedInstituteLabel;

    if (scope.isSuper) {
      return _SwitchableInstitute(
        name: name,
        onTap: () => showInstitutePickerDialog(context),
      );
    }

    return _StaticInstitute(name: name);
  }
}

class _StaticInstitute extends StatelessWidget {
  const _StaticInstitute({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'You can only view staff from this institute.',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: _InstituteLabel(name: name)),
              const SizedBox(width: 6),
              const Icon(
                Icons.lock_outline_rounded,
                size: 12,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchableInstitute extends StatelessWidget {
  const _SwitchableInstitute({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Switch institute',
      child: Material(
        color: AppColors.primarySoft.withAlpha(100),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
            child: Row(
              children: [
                const Icon(
                  Icons.account_balance_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(child: _InstituteLabel(name: name)),
                const SizedBox(width: 6),
                const Icon(
                  Icons.unfold_more_rounded,
                  size: 15,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InstituteLabel extends StatelessWidget {
  const _InstituteLabel({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'INSTITUTE',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 8.5,
            height: 1.1,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.55,
            color: AppColors.primary.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11.5,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }
}
