import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:job/components/colored_button.dart';
import 'package:job/components/floating_label_edit_box.dart';
import 'package:job/components/loadable_button.dart';
import 'package:job/components/progress_circular.dart';
import 'package:job/components/screen_action_bar.dart';
import 'package:job/components/screen_frame.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/modals/skill_modal.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:job/utils/project_wise/helper_functions.dart';

class PostProblemScreen extends StatefulWidget {
  const PostProblemScreen({super.key});

  @override
  State<PostProblemScreen> createState() => _PostProblemScreenState();
}

class _PostProblemScreenState extends State<PostProblemScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final picker = ImagePicker();

  bool _loading = false;

  int _uploadCount = 0;
  int _uploadTotal = 1;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _skillController = TextEditingController();

  PlatformFile? _selectedFile;

  final List<SkillModal> _skills = [];

  // Allowed attachment types
  final List<String> _allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'pdf',
    'doc',
    'docx',
    'csv',
    'ppt',
    'pptx',
    'xls',
    'xlsx',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // PICK FILE
  // ----------------------------------------------------------

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
        withData: false,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      // File size is in bytes
      const maxFileSize = 2 * 1024 * 1024;

      if (file.size > maxFileSize) {
        _showMessage('File size must be less than 2 MB.', isError: true);
        return;
      }

      setState(() {
        _selectedFile = file;
      });
    } catch (e) {
      _showMessage('Unable to select file.', isError: true);
    }
  }

  // ----------------------------------------------------------
  // REMOVE FILE
  // ----------------------------------------------------------

  void _removeFile() {
    setState(() {
      _selectedFile = null;
    });
  }

  // ----------------------------------------------------------
  // ADD SKILL
  // ----------------------------------------------------------

  void _addSkill() async {
    final SkillModal? skill = await addSkillFromMaster(context);

    print(skill);
    if (skill == null) {
      return;
    }
    setState(() {
      _skills.add(skill);
    });
  }

  void _removeSkill(int skill_id) {
    setState(() {
      _skills.removeWhere((element) => element.id == skill_id);
    });
  }

  bool _validateForm() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    if (_skills.isEmpty) {
      _showMessage('Please add at least one required skill.', isError: true);
      return false;
    }

    return true;
  }

  // ----------------------------------------------------------
  // POST DATA
  // ----------------------------------------------------------

  // Future<void> postData() async {
  //   if (!_validateForm()) {
  //     return;
  //   }

  //   setState(() {
  //     _loading = true;
  //   });

  //   try {
  //     final title = _titleController.text.trim();
  //     final description = _descriptionController.text.trim();

  //     final file = _selectedFile;

  //     /*
  //      * Your API call goes here.
  //      *
  //      * Example:
  //      *
  //      * await api.postProblem(
  //      *   title: title,
  //      *   description: description,
  //      *   skills: _skills,
  //      *   file: file,
  //      * );
  //      */

  //     debugPrint('Title: $title');
  //     debugPrint('Description: $description');
  //     debugPrint('Skills: $_skills');
  //     debugPrint('File: ${file?.name}');

  //     await Future.delayed(
  //       const Duration(seconds: 1),
  //     );

  //     if (!mounted) return;

  //     _showMessage(
  //       'Problem posted successfully.',
  //     );

  //     // Navigate back if required
  //     // Navigator.pop(context);
  //   } catch (e) {
  //     if (!mounted) return;

  //     _showMessage(
  //       'Failed to post problem.',
  //       isError: true,
  //     );
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _loading = false;
  //       });
  //     }
  //   }
  // }

  // ----------------------------------------------------------
  // MESSAGE
  // ----------------------------------------------------------

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }

    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }

    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  IconData _getFileIcon(String? extension) {
    switch (extension?.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_outlined;

      case 'doc':
      case 'docx':
        return Icons.description_outlined;

      case 'xls':
      case 'xlsx':
      case 'csv':
        return Icons.table_chart_outlined;

      case 'ppt':
      case 'pptx':
        return Icons.slideshow_outlined;

      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      titleBar: ScreenActionBar(title: 'Post a problem'),

      body: Form(
        key: _formKey,

        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // HEADER
              // ==================================================
              Text(
                'Tell us about your problem',
                style: getTextTheme().headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Provide enough details so the right person can '
                'understand and solve your problem.',
                style: getTextTheme(color: Colors.grey.shade600).bodyMedium,
              ),

              const SizedBox(height: 28),

              // ==================================================
              // PROBLEM DETAILS
              // ==================================================
              _sectionTitle(
                icon: Icons.description_outlined,
                title: 'Problem details',
              ),

              const SizedBox(height: 16),

              FloatingLabelEditBox(
                labelText: 'Title',
                controller: _titleController,
              ),

              const SizedBox(height: 20),

              FloatingLabelEditBox(
                labelText: 'Description',
                maxLines: 8,
                controller: _descriptionController,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // ATTACHMENT
              // ==================================================
              // _sectionTitle(
              //   icon: Icons.attach_file_outlined,
              //   title: 'Attachment',
              // ),

              // const SizedBox(height: 6),

              // Text(
              //   'Optional • PDF, DOC, CSV, PPTX, XLSX, JPG, PNG• Maximum 2 MB',
              //   style: getTextTheme(color: Colors.grey.shade600).bodySmall,
              // ),

              // const SizedBox(height: 14),

              // if (_selectedFile == null)
              //   _attachmentPicker()
              // else
              //   _selectedFileWidget(),

              // const SizedBox(height: 30),

              // Divider(),

              addVerticalSpace(12),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ----------------------------------------------------------
                  // SKILL HEADER
                  // ----------------------------------------------------------
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _sectionTitle(
                              icon: Icons.auto_awesome_outlined,
                              title: 'Required skills',
                            ),

                            const SizedBox(height: 4),

                            Text(
                              'Add the skills required to solve this problem.',
                              style: getTextTheme(
                                color: Colors.grey.shade600,
                              ).bodySmall,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      SizedBox(
                        height: 40,
                        width: 40,
                        child: ColoredButton(
                          onPressed: _addSkill,
                          child: const Icon(
                            Icons.add,
                            color: COLOR_BASE,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ----------------------------------------------------------
                  // SELECTED SKILLS
                  // ----------------------------------------------------------
                  if (_skills.isNotEmpty) ...[
                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),

                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,

                        children: _skills.map((skill) {
                          return _skillChip(skill);
                        }).toList(),
                      ),
                    ),
                  ],

                  // Optional empty state
                  if (_skills.isEmpty) ...[
                    const SizedBox(height: 14),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade200),
                      ),

                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 18,
                            color: Colors.grey.shade500,
                          ),

                          const SizedBox(width: 8),

                          Text(
                            'No skills added yet.',
                            style: getTextTheme(
                              color: Colors.grey.shade500,
                            ).bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 36),

              // ==================================================
              // POST BUTTON
              // ==================================================
              LoadableButton(
                name: 'Post Problem',
                isLoading: _loading,
                onClicked: postData,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // SECTION TITLE
  // ==========================================================

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: COLOR_PRIMARY.withOpacity(.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 19, color: COLOR_PRIMARY),
        ),

        const SizedBox(width: 10),

        Text(
          title,
          style: getTextTheme().titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // ATTACHMENT PICKER
  // ==========================================================

  Widget _attachmentPicker() {
    return InkWell(
      onTap: _pickFile,

      borderRadius: BorderRadius.circular(12),

      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
          color: Colors.grey.shade50,
        ),

        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color: COLOR_PRIMARY.withOpacity(.10),
                shape: BoxShape.circle,
              ),

              child: Icon(
                Icons.cloud_upload_outlined,
                color: COLOR_PRIMARY,
                size: 25,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Choose a file',
              style: getTextTheme().titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              'Click to browse from your device',
              style: getTextTheme(color: Colors.grey.shade600).bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // SELECTED FILE
  // ==========================================================

  Widget _selectedFileWidget() {
    final file = _selectedFile!;

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: COLOR_PRIMARY.withOpacity(.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: COLOR_PRIMARY.withOpacity(.20)),
      ),

      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,

            decoration: BoxDecoration(
              color: COLOR_PRIMARY.withOpacity(.10),
              borderRadius: BorderRadius.circular(9),
            ),

            child: Icon(_getFileIcon(file.extension), color: COLOR_PRIMARY),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: getTextTheme().bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  '${file.extension?.toUpperCase() ?? ''} • '
                  '${_formatFileSize(file.size)}',
                  style: getTextTheme(color: Colors.grey.shade600).bodySmall,
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Remove file',
            onPressed: _removeFile,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  Widget _skillChip(dynamic skill) {
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 6, top: 7, bottom: 7),

      decoration: BoxDecoration(
        color: COLOR_PRIMARY.withOpacity(.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: COLOR_PRIMARY.withOpacity(.18)),
      ),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: COLOR_PRIMARY),

          const SizedBox(width: 6),

          Text(
            skill.name,
            style: getTextTheme(
              color: COLOR_PRIMARY,
            ).bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),

          const SizedBox(width: 4),

          InkWell(
            onTap: () {
              _removeSkill(skill.id);
            },

            borderRadius: BorderRadius.circular(20),

            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(Icons.close, size: 15, color: COLOR_PRIMARY),
            ),
          ),
        ],
      ),
    );
  }

  bool error() {
    return (_titleController.text.isEmpty &&
        _descriptionController.text.isEmpty);
  }

  postData() async {
    if (error()) {
      showAlert(
        context,
        'Error!',
        'Complete the form to post the problem.',
        isError: true,
      );
      return;
    }

    var body = {
      "title": _titleController.text,
      "description": _descriptionController.text,
      "file": _selectedFile?.bytes,
      "user_id": await getUserId(),
      "skills": _skills.map((skill) => skill.id).toList(),
    };

    print(body);
    setState(() {
      _loading = true;
    });

    ApiResponse response = await postService(URL_POST_PROBLEM, body);

    setState(() {
      _loading = false;
    });

    if (response.isSuccess) {
      showAlert(context, "Alert!", "${response.body['message']}");
    }

  }

  emptyAllField() {
    _titleController.clear();
    _descriptionController.clear();
    setState(() {});
  }
}
