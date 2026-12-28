import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:agroekoturizam/blocs/support_tickets/support_tickets_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:agroekoturizam/core/constants/app_colors.dart';
import 'package:agroekoturizam/core/constants/app_dimensions.dart';
import 'package:agroekoturizam/core/constants/app_strings.dart';
import 'package:agroekoturizam/models/support_attachment.dart';
import 'package:agroekoturizam/models/support_ticket.dart';
import 'package:agroekoturizam/widgets/dashed_border_box.dart';
import 'package:agroekoturizam/widgets/labeled_text_field.dart';
import 'package:agroekoturizam/widgets/primary_button.dart';
import 'package:agroekoturizam/widgets/screen_header.dart';

import '../../blocs/auth/auth_bloc.dart';

enum _AttachmentSource { camera, gallery, document }

class NewSupportTicketScreen extends StatefulWidget {
  const NewSupportTicketScreen({super.key});

  @override
  State<NewSupportTicketScreen> createState() => _NewSupportTicketScreenState();
}

class _NewSupportTicketScreenState extends State<NewSupportTicketScreen> {
  // A getter so the labels follow the current language; the selection is
  // kept as an index so it survives a language switch.
  // The index points into SupportTicket.types, the backend's ticket types.
  static List<String> get _categories => [
    for (final type in SupportTicket.types) SupportTicket.labelForType(type),
  ];

  // The backend's limits (the same checks as the website's contact form).
  static const _titleLength = (min: 4, max: 160);
  static const _descriptionLength = (min: 10, max: 4000);

  /// The backend's ticket type for each of [_categories]. It has no
  /// profile type, so "Профил" goes as `Other`.
  static const List<String> _types = [
    'Booking',
    'Listing',
    'Payment',
    'Other',
    'Other',
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  int _categoryIndex = 0;
  SupportAttachment? _attachment;
  bool _isValid = false;

  /// Something was typed, but the title or description is too short (or
  /// too long).
  bool _showLengthHint = false;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_updateValidity);
    _descriptionController.addListener(_updateValidity);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _updateValidity() {
    final title = _titleController.text.trim().length;
    final description = _descriptionController.text.trim().length;
    final isValid =
        title >= _titleLength.min &&
        title <= _titleLength.max &&
        description >= _descriptionLength.min &&
        description <= _descriptionLength.max;
    final showHint = !isValid && (title > 0 || description > 0);
    if (isValid != _isValid || showHint != _showLengthHint) {
      setState(() {
        _isValid = isValid;
        _showLengthHint = showHint;
      });
    }
  }

  Future<_AttachmentSource?> _showAttachmentSourceSheet() {
    return showModalBottomSheet<_AttachmentSource>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.dsRadiusLg),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: AppColors.agroForest950,
              ),
              title: Text(AppStrings.imageSourceGallery),
              onTap: () =>
                  Navigator.pop(sheetContext, _AttachmentSource.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: AppColors.agroForest950,
              ),
              title: Text(AppStrings.imageSourceCamera),
              onTap: () =>
                  Navigator.pop(sheetContext, _AttachmentSource.camera),
            ),
            ListTile(
              leading: const Icon(
                Icons.insert_drive_file_outlined,
                color: AppColors.agroForest950,
              ),
              title: Text(AppStrings.attachmentSourceDocument),
              onTap: () =>
                  Navigator.pop(sheetContext, _AttachmentSource.document),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAttachment() async {
    final source = await _showAttachmentSourceSheet();
    if (source == null) return;

    if (source == _AttachmentSource.document) {
      final result = await FilePicker.platform.pickFiles();
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      setState(() {
        _attachment = SupportAttachment(
          fileName: file.name,
          localPath: file.path ?? '',
          type: SupportAttachmentType.document,
          sizeBytes: file.size,
        );
      });
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: source == _AttachmentSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null) return;
    final sizeBytes = await picked.length();
    setState(() {
      _attachment = SupportAttachment(
        fileName: picked.name,
        localPath: picked.path,
        type: SupportAttachmentType.image,
        sizeBytes: sizeBytes,
      );
    });
  }

  void _removeAttachment() => setState(() => _attachment = null);

  /// Signed in: sent to the backend; the screen closes once it's saved
  /// (see `build`'s listener). Signed out: kept on this device.
  void _handleSubmit() {
    if (!_isValid) return;
    if (context.read<AuthBloc>().state.isLoggedIn) {
      context.read<SupportTicketsBloc>().add(
        SupportTicketSubmitted(
          type: _types[_categoryIndex],
          subject: _titleController.text,
          description: _descriptionController.text,
          attachment: _attachment,
        ),
      );
      return;
    }
    context.read<SupportTicketsBloc>().add(
      SupportTicketCreated(
        category: SupportTicket.types[_categoryIndex],
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        attachment: _attachment,
      ),
    );
  }

  /// Sent: back to My Tickets, which shows the new ticket first. Failed:
  /// the form stays filled in, with the reason in a snackbar.
  void _onCreateChanged(BuildContext context, SupportTicketsState state) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final create = state.create;
    if (create.status == TicketCreateStatus.created) {
      messenger.showSnackBar(SnackBar(content: Text(AppStrings.newTicketSent)));
      Navigator.of(context).pop();
    } else if (create.status == TicketCreateStatus.failed) {
      final message = create.attachmentFailed
          ? AppStrings.newTicketAttachmentFailed
          : (create.error?.message ?? AppStrings.newTicketFailed);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _onCreateChanged(BuildContext context, SupportTicketsState state) {
    final create = state.create;
    if (create.status == SupportTicketCreateStatus.sent) {
      // My Tickets shows the reloaded list, new ticket first.
      Navigator.of(context).pop();
    } else if (create.status == SupportTicketCreateStatus.failed) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(create.error?.message ?? AppStrings.newTicketFailed),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sending = context.select(
      (SupportTicketsBloc bloc) =>
          bloc.state.create.status == TicketCreateStatus.sending,
    );
    return BlocListener<SupportTicketsBloc, SupportTicketsState>(
      listenWhen: (before, now) =>
          before.create.status != now.create.status &&
          now.create.status != TicketCreateStatus.sending,
      listener: _onCreateChanged,
      child: _buildScreen(sending: sending),
    );
  }

  Widget _buildScreen({required bool sending}) {
    return BlocListener<SupportTicketsBloc, SupportTicketsState>(
      listenWhen: (before, now) => before.create.status != now.create.status,
      listener: _onCreateChanged,
      child: _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final sending = context.select(
      (SupportTicketsBloc bloc) =>
          bloc.state.create.status == SupportTicketCreateStatus.sending,
    );
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          ScreenHeader(
            title: AppStrings.newTicketTitle,
            subtitle: AppStrings.newTicketSubtitle,
            titleFontSize: AppDimensions.dsHeaderSubtitleTitleFontSize,
            bottomPadding: AppDimensions.dsCompactHeaderBottomPadding,
            contentGap: AppDimensions.dsHeaderSubtitleGap,
            subtitleFontSize: AppDimensions.dsSubheadingFontSize,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppDimensions.dsBodyHorizontalPadding,
                  right: AppDimensions.dsBodyHorizontalPadding,
                  top: AppDimensions.dsBodyTopPadding,
                  bottom: AppDimensions.profileBodyBottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _CategoryField(
                      categories: _categories,
                      value: _categories[_categoryIndex],
                      onChanged: (value) => setState(
                        () => _categoryIndex = _categories.indexOf(value),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.newTicketBodyGap),
                    LabeledTextField(
                      label: AppStrings.newTicketTitleLabel,
                      hintText: AppStrings.newTicketTitlePlaceholder,
                      controller: _titleController,
                    ),
                    const SizedBox(height: AppDimensions.newTicketBodyGap),
                    _DescriptionField(controller: _descriptionController),
                    const SizedBox(height: AppDimensions.newTicketBodyGap),
                    _AttachmentField(
                      attachment: _attachment,
                      onTap: _pickAttachment,
                      onRemove: _removeAttachment,
                    ),
                    const SizedBox(height: AppDimensions.newTicketBodyGap),
                    if (_showLengthHint) ...[
                      Text(
                        AppStrings.newTicketLengthHint,
                        style: const TextStyle(
                          fontSize: AppDimensions.dsFieldLabelFontSize,
                          color: AppColors.agroInk500,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.dsFieldGap),
                    ],
                    PrimaryButton(
                      label: sending
                          ? AppStrings.newTicketSending
                          : AppStrings.newTicketSubmitButton,
                      backgroundColor: AppColors.actionPrimary,
                      disabledForegroundColor: AppColors.white,
                      onPressed: _isValid && !sending ? _handleSubmit : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.categories,
    required this.value,
    required this.onChanged,
  });

  final List<String> categories;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.newTicketCategoryLabel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroForest950,
          ),
        ),
        const SizedBox(height: AppDimensions.newTicketFieldGap),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.dsInputHorizontalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.profileStatCardBorder),
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.agroInk500,
              ),
              style: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dsInputFontSize,
                color: AppColors.agroForest950,
              ),
              items: [
                for (final category in categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (selected) {
                if (selected != null) onChanged(selected);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _DescriptionField extends StatelessWidget {
  const _DescriptionField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.newTicketDescriptionLabel,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppDimensions.dsFieldLabelFontSize,
            color: AppColors.agroForest950,
          ),
        ),
        const SizedBox(height: AppDimensions.newTicketFieldGap),
        Container(
          width: double.infinity,
          height: AppDimensions.newTicketTextareaHeight,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.dsInputHorizontalPadding,
            vertical: AppDimensions.dsInputVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border.all(color: AppColors.profileStatCardBorder),
            borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
          ),
          child: TextField(
            controller: controller,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            style: const TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: AppDimensions.dsInputFontSize,
              color: AppColors.agroForest950,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.newTicketDescriptionPlaceholder,
              hintStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: AppDimensions.dsInputFontSize,
                color: AppColors.profileSecondaryText,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}

class _AttachmentField extends StatelessWidget {
  const _AttachmentField({
    required this.attachment,
    required this.onTap,
    required this.onRemove,
  });

  final SupportAttachment? attachment;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  String _formatSize(int? bytes) {
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final current = attachment;
    if (current == null) {
      return GestureDetector(
        onTap: onTap,
        child: DashedBorderBox(
          radius: AppDimensions.dsRadiusMd,
          child: SizedBox(
            width: double.infinity,
            height: AppDimensions.newTicketAttachmentBoxHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.newTicketAttachmentLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: AppDimensions.dsFieldLabelFontSize,
                    color: AppColors.agroForest950,
                  ),
                ),
                const SizedBox(height: AppDimensions.newTicketAttachmentBoxGap),
                Text(
                  AppStrings.newTicketAttachmentOptional,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: AppDimensions.newTicketAttachmentSubtextFontSize,
                    color: AppColors.profileSecondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.dsInputHorizontalPadding,
        vertical: AppDimensions.dsInputVerticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.profileStatCardBorder),
        borderRadius: BorderRadius.circular(AppDimensions.dsRadiusMd),
      ),
      child: Row(
        children: [
          Icon(
            current.type == SupportAttachmentType.image
                ? Icons.image_outlined
                : Icons.insert_drive_file_outlined,
            size: AppDimensions.newTicketAttachmentRowIconSize,
            color: AppColors.agroInk500,
          ),
          const SizedBox(width: AppDimensions.newTicketAttachmentRowGap),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    current.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimensions.dsFieldLabelFontSize,
                      color: AppColors.agroForest950,
                    ),
                  ),
                  if (current.sizeBytes != null)
                    Text(
                      _formatSize(current.sizeBytes),
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize:
                            AppDimensions.newTicketAttachmentSubtextFontSize,
                        color: AppColors.profileSecondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ),
          IconButton(
            onPressed: onRemove,
            icon: const Icon(
              Icons.close,
              size: AppDimensions.newTicketAttachmentRowIconSize,
              color: AppColors.agroInk500,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }
}
