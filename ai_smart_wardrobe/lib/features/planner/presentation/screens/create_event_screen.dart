import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/settings_list.dart';
import '../../../outfits/domain/entities/occasion.dart';
import '../../../outfits/presentation/widgets/occasion_grid.dart';
import '../cubit/create_event_cubit.dart';

/// 07 · 02 Planner — Create Event
class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({super.key});

  Future<void> _chooseOccasion(BuildContext context) async {
    final cubit = context.read<CreateEventCubit>();
    final choice = await showAppBottomSheet<Occasion>(
      context: context,
      title: 'Occasion',
      builder: (_) => _OccasionSheet(initial: cubit.state.occasion),
    );
    if (choice != null) cubit.occasionChanged(choice);
  }

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<CreateEventCubit>();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: cubit.state.date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date != null) cubit.dateChanged(date);
  }

  Future<void> _pickTimes(BuildContext context) async {
    final cubit = context.read<CreateEventCubit>();
    final start = await showTimePicker(
      context: context,
      initialTime: cubit.state.start,
      helpText: 'Starts at',
    );
    if (start == null || !context.mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: cubit.state.end ??
          TimeOfDay(hour: (start.hour + 3) % 24, minute: start.minute),
      helpText: 'Ends at (optional)',
      cancelText: 'No end time',
    );
    cubit.timesChanged(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<CreateEventCubit, CreateEventState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.status == CreateEventStatus.saved) {
            if (state.styleWithAi) {
              context.pushReplacement(AppRoutes.event(state.savedId!));
            } else {
              context.pop();
            }
          } else if (state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
          }
        },
        builder: (context, state) {
          final cubit = context.read<CreateEventCubit>();
          final f = DateFormat.jm();
          DateTime at(TimeOfDay t) => DateTime(2000, 1, 1, t.hour, t.minute);
          final times = state.end == null
              ? f.format(at(state.start))
              : '${DateFormat('h:mm').format(at(state.start))} – '
                  '${f.format(at(state.end!))}';
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => context.pop(),
                            icon: const AppIcon(AppIcons.close),
                          ),
                          Expanded(
                            child: Text(
                              'New event',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.titleSmall,
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        AppSpacing.s8,
                        AppSpacing.s20,
                        AppSpacing.s32,
                      ),
                      children: [
                        AppTextField(
                          label: 'Event name',
                          hint: 'e.g. Lina & Omar’s wedding',
                          leadingIcon: AppIcons.pencil,
                          initialValue: state.name,
                          textCapitalization: TextCapitalization.sentences,
                          onChanged: cubit.nameChanged,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        SettingsList(
                          rows: [
                            SettingsRow(
                              icon: state.occasion?.icon ?? AppIcons.gem,
                              title: 'Occasion',
                              value: state.occasion?.label ?? 'Choose',
                              onTap: () => _chooseOccasion(context),
                            ),
                            SettingsRow(
                              icon: AppIcons.calendar,
                              title: 'Date',
                              value: DateFormat('EEE, d MMM y').format(state.date),
                              onTap: () => _pickDate(context),
                            ),
                            SettingsRow(
                              icon: AppIcons.clock,
                              title: 'Time',
                              value: times,
                              onTap: () => _pickTimes(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        AppTextField(
                          label: 'Location',
                          hint: 'Where is it?',
                          leadingIcon: AppIcons.mapPin,
                          initialValue: state.location,
                          textCapitalization: TextCapitalization.words,
                          onChanged: cubit.locationChanged,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Text(
                          'Dress code',
                          style: AppTextStyles.labelMedium
                              .copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.s10),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: [
                            for (final code in DressCode.values)
                              AppChip(
                                label: code.label,
                                selected: state.dressCode == code,
                                onTap: () => cubit.dressCodeChanged(code),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        SettingsList(
                          rows: [
                            SettingsRow(
                              icon: AppIcons.sparkles,
                              title: 'Style it with AI',
                              subtitle: 'Get a recommended outfit right away',
                              toggle: state.styleWithAi,
                              onToggle: cubit.styleWithAiChanged,
                            ),
                            SettingsRow(
                              icon: AppIcons.bell,
                              title: 'Remind me',
                              subtitle: 'The night before, with the weather',
                              toggle: state.remind,
                              onToggle: cubit.remindChanged,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                AppButton(
                  label: state.styleWithAi ? 'Create & style it' : 'Create event',
                  leadingIcon: state.styleWithAi ? AppIcons.sparkles : null,
                  isLoading: state.status == CreateEventStatus.saving,
                  onPressed: state.canSave ? cubit.save : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OccasionSheet extends StatefulWidget {
  const _OccasionSheet({required this.initial});

  final Occasion? initial;

  @override
  State<_OccasionSheet> createState() => _OccasionSheetState();
}

class _OccasionSheetState extends State<_OccasionSheet> {
  late Occasion? _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OccasionGrid(
            selected: _selected,
            onSelected: (o) => setState(() => _selected = o),
          ),
          const SizedBox(height: AppSpacing.s20),
          AppButton(
            label: 'Done',
            onPressed:
                _selected == null ? null : () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}
