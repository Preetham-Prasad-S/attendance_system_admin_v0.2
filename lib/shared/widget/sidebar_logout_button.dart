import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dependency_injection.dart';
import '../../core/theme/app_colors.dart';
import '../../core/usecase/no_params.dart';

class SidebarLogoutButton extends ConsumerStatefulWidget {
  const SidebarLogoutButton({super.key});

  @override
  ConsumerState<SidebarLogoutButton> createState() =>
      _SidebarLogoutButtonState();
}

class _SidebarLogoutButtonState extends ConsumerState<SidebarLogoutButton> {
  bool _isSigningOut = false;

  Future<void> _handleSignOut() async {
    if (_isSigningOut) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSigningOut = true);

    final result = await ref.read(signOutUseCaseProvider)(const NoParams());

    if (!mounted) return;

    result.fold((failure) {
      setState(() => _isSigningOut = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(failure.toString()),
            backgroundColor: AppColors.danger,
          ),
        );
    }, (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Material(
        color: AppColors.transperant,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: _isSigningOut ? null : _handleSignOut,
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 36,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  if (_isSigningOut)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.danger,
                      ),
                    )
                  else
                    const Icon(
                      Icons.logout_rounded,
                      size: 16,
                      color: AppColors.danger,
                    ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Log Out',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
