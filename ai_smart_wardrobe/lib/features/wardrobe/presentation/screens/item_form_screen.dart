import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/constants/app_theme.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/dashed_border.dart';
import '../../../../core/widgets/item_image.dart';
import '../../../../core/widgets/swatch_button.dart';
import '../../domain/entities/clothing_colors.dart';
import '../../domain/entities/clothing_item_entity.dart';
import '../cubit/item_form_cubit.dart';

/// 08 · Edit Item, 11 · Add — Enter Manually, and the AI review's
/// "Edit details".
class ItemFormScreen extends StatelessWidget {
  const ItemFormScreen({super.key});

  Future<void> _pickPhoto(BuildContext context) async {
    final cubit = context.read<ItemFormCubit>();
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file == null) return;
    await cubit.photoPicked(await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightScreenOverlay,
      child: BlocConsumer<ItemFormCubit, ItemFormState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            (current.message != null && previous.message != current.message),
        listener: (context, state) {
          if (state.message != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message!)));
            context.read<ItemFormCubit>().clearMessage();
          }
          if (state.status == ItemFormStatus.saved) {
            if (state.mode == ItemFormMode.edit) {
              context.pop();
            } else {
              context.go(AppRoutes.item(state.savedId!));
            }
          }
        },
        builder: (context, state) {
          final cubit = context.read<ItemFormCubit>();
          final (title, action) = switch (state.mode) {
            ItemFormMode.edit => ('Edit item', 'Save changes'),
            ItemFormMode.manual => ('Add manually', 'Add to wardrobe'),
            ItemFormMode.review => ('Edit details', 'Save to wardrobe'),
          };

          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppTopBar(title: title),
                  Expanded(
                    child: state.status == ItemFormStatus.loading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accentDefault,
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.s20,
                              AppSpacing.s8,
                              AppSpacing.s20,
                              AppSpacing.s32,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (state.mode == ItemFormMode.manual)
                                  _PhotoPrompt(
                                    imagePath: state.imagePath,
                                    onTap: () => _pickPhoto(context),
                                  )
                                else
                                  _ItemHeader(
                                    state: state,
                                    onChangePhoto: () => _pickPhoto(context),
                                  ),
                                const SizedBox(height: AppSpacing.s24),
                                AppTextField(
                                  label: 'Name',
                                  hint: 'e.g. Navy Wool Overcoat',
                                  initialValue: state.name,
                                  textCapitalization: TextCapitalization.words,
                                  onChanged: cubit.nameChanged,
                                ),
                                const _Label('Category'),
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    for (final c in ClothingCategory.values)
                                      AppChip(
                                        label: c.label,
                                        size: AppChipSize.medium,
                                        selected: state.category == c,
                                        onTap: () => cubit.categoryChanged(c),
                                      ),
                                  ],
                                ),
                                const _Label('Color'),
                                _ColorPicker(
                                  selected: state.colorName,
                                  onSelected: cubit.colorChanged,
                                ),
                                const _Label('Season'),
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    for (final s in Season.values)
                                      AppChip(
                                        label: s.label,
                                        size: AppChipSize.medium,
                                        selected: state.seasons.contains(s),
                                        onTap: () => cubit.toggleSeason(s),
                                      ),
                                  ],
                                ),
                                const _Label('Occasions'),
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    for (final o
                                        in ItemFormState.occasionOptions)
                                      AppChip(
                                        label: o,
                                        size: AppChipSize.medium,
                                        selected: state.occasions.contains(o),
                                        onTap: () => cubit.toggleOccasion(o),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.s24),
                                AppTextField(
                                  label: 'Brand (optional)',
                                  hint: 'e.g. COS, Arket, Uniqlo',
                                  initialValue: state.brand,
                                  textCapitalization: TextCapitalization.words,
                                  onChanged: cubit.brandChanged,
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: BottomActionBar(
              children: [
                AppButton(
                  label: action,
                  isLoading: state.status == ItemFormStatus.saving,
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

/// Edit / review header: thumbnail, name, "Added today · AI-tagged",
/// "Change photo".
class _ItemHeader extends StatelessWidget {
  const _ItemHeader({required this.state, required this.onChangePhoto});

  final ItemFormState state;
  final VoidCallback onChangePhoto;

  @override
  Widget build(BuildContext context) {
    final original = state.original;
    final added = original == null
        ? 'Added today'
        : DateUtils.isSameDay(original.addedAt, DateTime.now())
            ? 'Added today'
            : 'Added ${DateFormat('d MMM').format(original.addedAt)}';
    final tagged = original?.aiTagged ?? false;
    return Row(
      children: [
        SizedBox(
          width: 64,
          height: 80,
          child: ItemImage(
            state.imagePath,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.name.isEmpty ? 'New piece' : state.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelLarge,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                tagged ? '$added · AI-tagged' : added,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        AppButton(
          label: 'Change photo',
          variant: AppButtonVariant.outline,
          size: AppButtonSize.small,
          fullWidth: false,
          onPressed: onChangePhoto,
        ),
      ],
    );
  }
}

/// Dashed "Add a photo (optional)" card for manual entry.
class _PhotoPrompt extends StatelessWidget {
  const _PhotoPrompt({required this.imagePath, required this.onTap});

  final String imagePath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DashedBorder(
        radius: AppRadius.lg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 80,
                child: imagePath.isEmpty
                    ? Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.bgSubtle,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: const AppIcon(
                          AppIcons.camera,
                          size: 22,
                          color: AppColors.iconSecondary,
                        ),
                      )
                    : ItemImage(
                        imagePath,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      imagePath.isEmpty ? 'Add a photo (optional)' : 'Photo added',
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      imagePath.isEmpty
                          ? 'You can add one later. AI tags work best with a '
                              'photo.'
                          : 'Tap to choose a different one.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal palette; the color the form opened with is shown first (the
/// order stays put while the user picks, so the list doesn't jump).
class _ColorPicker extends StatefulWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  State<_ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<_ColorPicker> {
  late final List<String> _names = [
    ?widget.selected,
    ...ClothingColors.palette.keys.where((n) => n != widget.selected),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _names.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s12),
        itemBuilder: (context, index) {
          final name = _names[index];
          return SwatchButton(
            name: name,
            argb: ClothingColors.palette[name] ?? 0xFF9A9691,
            selected: name == widget.selected,
            onTap: () => widget.onSelected(name),
          );
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s24, bottom: AppSpacing.s12),
      child: Text(
        text,
        style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
