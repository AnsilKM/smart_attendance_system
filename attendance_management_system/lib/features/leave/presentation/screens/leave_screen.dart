import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../providers/leave_provider.dart';

class LeaveScreen extends ConsumerWidget {
  const LeaveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaveState = ref.watch(leaveProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            if (leaveState.isLoading)
              const LinearProgressIndicator(
                backgroundColor: Colors.transparent,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 2,
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(leaveProvider.notifier).getMyLeaves(),
                backgroundColor: AppColors.surface,
                color: AppColors.primary,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics()),
                  slivers: [
                    // ── Custom Header ──────────────────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('LEAVE WALLET',
                                    style: AppTypography.overline.copyWith(
                                        color: AppColors.primary,
                                        letterSpacing: 2)),
                                Text('Management',
                                    style: AppTypography.displaySmall.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 24)),
                              ],
                            ),
                            _ApplyButton(
                                onPressed: () =>
                                    _showApplyLeaveSheet(context, ref)),
                          ],
                        ),
                      ),
                    ),

                    // ── Wallet Balance Cards ───────────────────────────────────
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: 140,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _WalletCard(
                                label: 'Vacation',
                                balance: (15 -
                                        leaveState.myLeaves
                                            .where((e) => e.type == 'VACATION')
                                            .length)
                                    .toString()
                                    .padLeft(2, '0'),
                                color: AppColors.primary,
                                icon: Icons.beach_access_rounded),
                            const Gap(16),
                            _WalletCard(
                                label: 'Sick Leave',
                                balance: (10 -
                                        leaveState.myLeaves
                                            .where((e) => e.type == 'SICK')
                                            .length)
                                    .toString()
                                    .padLeft(2, '0'),
                                color: AppColors.secondary,
                                icon: Icons.medical_services_rounded),
                            const Gap(16),
                            _WalletCard(
                                label: 'Casual',
                                balance: (05 -
                                        leaveState.myLeaves
                                            .where((e) => e.type == 'CASUAL')
                                            .length)
                                    .toString()
                                    .padLeft(2, '0'),
                                color: AppColors.accent,
                                icon: Icons.event_available_rounded),
                          ],
                        ),
                      ),
                    ),

                    const SliverToBoxAdapter(child: Gap(30)),

                    // ── Application History Header ─────────────────────────────
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Text('LOG HISTORY',
                            style: AppTypography.overline
                                .copyWith(color: AppColors.textHint)),
                      ),
                    ),
                    const SliverToBoxAdapter(child: Gap(16)),

                    if (leaveState.myLeaves.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                            child: Text('No activity logs found.',
                                style: TextStyle(
                                    color: AppColors.textHint, fontSize: 12))),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 110),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _LeaveLogCard(
                                        leave: leaveState.myLeaves[index])
                                    .animate()
                                    .fadeIn(delay: (index * 50).ms)
                                    .slideY(begin: 0.1),
                              );
                            },
                            childCount: leaveState.myLeaves.length,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showApplyLeaveSheet(BuildContext context, WidgetRef ref) {
    final reasonController = TextEditingController();
    String selectedType = 'VACATION';
    DateTime? startDate;
    DateTime? endDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: EdgeInsets.fromLTRB(24, 15, 24, MediaQuery.of(context).viewInsets.bottom + 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 35, height: 3, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const Gap(24),
                Text('NEW APPLICATION', style: AppTypography.overline.copyWith(color: AppColors.primary)),
                const Gap(8),
                Text('Request Absence', style: AppTypography.headlineMedium.copyWith(fontWeight: FontWeight.w800)),
                const Gap(24),
                
                _LegacyDropdown(
                  value: selectedType,
                  onChanged: (v) => setSheetState(() => selectedType = v!),
                ),
                const Gap(16),
                Row(
                  children: [
                    Expanded(
                      child: _LegacyDatePicker(
                        label: 'START',
                        date: startDate,
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (p != null) setSheetState(() => startDate = p);
                        },
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: _LegacyDatePicker(
                        label: 'END',
                        date: endDate,
                        onTap: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: startDate ?? DateTime.now(),
                            firstDate: startDate ?? DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (p != null) setSheetState(() => endDate = p);
                        },
                      ),
                    ),
                  ],
                ),
                const Gap(16),
                TextField(
                  controller: reasonController,
                  maxLines: 2,
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'REASON FOR ABSENCE',
                    labelStyle: AppTypography.labelSmall.copyWith(fontSize: 9),
                    filled: true,
                    fillColor: AppColors.background,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primary)),
                  ),
                ),
                const Gap(24),
                
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (startDate == null || endDate == null) return;
                      final success = await ref.read(leaveProvider.notifier).applyLeave(
                        startDate: startDate!,
                        endDate: endDate!,
                        type: selectedType,
                        reason: reasonController.text,
                      );
                      if (success && context.mounted) Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text('TRANSMIT REQUEST', style: AppTypography.buttonText.copyWith(fontSize: 12, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          );
        }
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  final String label;
  final String balance;
  final Color color;
  final IconData icon;

  const _WalletCard({required this.label, required this.balance, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border, width: 0.5),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.surface, AppColors.surface.withValues(alpha: 0.8)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 16),
          ),
          const Spacer(),
          Text(balance, style: AppTypography.displaySmall.copyWith(fontWeight: FontWeight.w800, fontSize: 24)),
          Text(label.toUpperCase(), style: AppTypography.labelSmall.copyWith(fontSize: 8, color: AppColors.textHint, letterSpacing: 1)),
        ],
      ),
    );
  }
}

class _LeaveLogCard extends StatelessWidget {
  final dynamic leave;
  const _LeaveLogCard({required this.leave});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 35,
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
          ),
          const Gap(16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(leave.type, style: AppTypography.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                Text(
                  '${DateFormat('MMM dd').format(leave.startDate)} - ${DateFormat('MMM dd').format(leave.endDate)}',
                  style: AppTypography.labelSmall.copyWith(color: AppColors.textHint, fontSize: 10),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              leave.status,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 9, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _ApplyButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10)],
        ),
        child: Row(
          children: [
            const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            const Gap(6),
            Text('APPLY', style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

class _LegacyDropdown extends StatelessWidget {
  final String value;
  final Function(String?) onChanged;
  const _LegacyDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      items: const ['VACATION', 'SICK', 'CASUAL', 'UNPAID']
          .map((e) => DropdownMenuItem(value: e, child: Text(e, style: AppTypography.bodySmall)))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: 'LEAVE CATEGORY',
        labelStyle: AppTypography.labelSmall.copyWith(fontSize: 9),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.border)),
      ),
    );
  }
}

class _LegacyDatePicker extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;
  const _LegacyDatePicker({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelSmall.copyWith(fontSize: 8, color: AppColors.textHint)),
            const Gap(4),
            Text(date != null ? DateFormat('MMM dd, yyyy').format(date!) : 'SET DATE', style: AppTypography.bodySmall.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
