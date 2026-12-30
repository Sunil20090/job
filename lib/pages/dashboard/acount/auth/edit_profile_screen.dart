import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:job/components/floating_label_edit_box.dart';
import 'package:job/components/profile_thumbnail.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/constants/url_constant.dart';
import 'package:job/pages/common_pages/image_view_screen.dart';
import 'package:job/user/user_service.dart';
import 'package:job/utils/api_service.dart';
import 'package:job/utils/common_function.dart';

class EditProfileScreen extends StatefulWidget {
  final dynamic accountDetails;
  final VoidCallback onChange;

  const EditProfileScreen({
    super.key,
    required this.accountDetails,
    required this.onChange,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool isLoading = false;
  File? _localImageFile;

  @override
  void initState() {
    super.initState();

    _nameController.text = widget.accountDetails['name'] ?? '';
    _descriptionController.text = widget.accountDetails['description'] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String username = widget.accountDetails['username']?.toString() ?? '';

    final String? thumbnailUrl = widget.accountDetails['thumbnail_url']
        ?.toString();

    final String? imageUrl = widget.accountDetails['image_url']?.toString();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF6F7F9),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: COLOR_BLACK,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Edit Profile',
          style: getTextTheme(
            color: COLOR_BLACK,
          ).titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileHeader(
                      username: username,
                      thumbnailUrl: thumbnailUrl,
                      imageUrl: imageUrl,
                    ),

                    const SizedBox(height: 28),

                    _buildSectionTitle(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Information',
                      subtitle: 'Update your basic profile information',
                    ),

                    const SizedBox(height: 14),

                    _buildInputCard(
                      child: Column(
                        children: [
                          FloatingLabelEditBox(
                            labelText: 'Name',
                            controller: _nameController,
                          ),
                          const SizedBox(height: 18),
                          FloatingLabelEditBox(
                            labelText: 'Description',
                            maxLines: 5,
                            controller: _descriptionController,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildSectionTitle(
                      icon: Icons.info_outline_rounded,
                      title: 'Profile Preview',
                      subtitle:
                          'This information will be visible on your profile',
                    ),

                    const SizedBox(height: 14),

                    _buildPreviewCard(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PROFILE HEADER
  // ---------------------------------------------------------------------------

  Widget _buildProfileHeader({
    required String username,
    required String? thumbnailUrl,
    required String? imageUrl,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: () {
                  if (_localImageFile != null ||
                      imageUrl != null ||
                      thumbnailUrl != null) {
                    _openProfileImage();
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: COLOR_PRIMARY.withOpacity(0.15),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: COLOR_PRIMARY.withOpacity(0.08),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ProfileThumbnail(
                    tag: widget.accountDetails['name'] ?? username,
                    onClicked: null,
                    width: 130,
                    height: 130,
                    radius: 65,
                    file: _localImageFile,
                    thumnail_url: thumbnailUrl,
                    imageUrl: imageUrl,
                  ),
                ),
              ),

              Positioned(
                right: 2,
                bottom: 2,
                child: GestureDetector(
                  onTap: editImage,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: COLOR_PRIMARY,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            _nameController.text.trim().isEmpty
                ? 'Your Name'
                : _nameController.text.trim(),
            textAlign: TextAlign.center,
            style: getTextTheme(
              color: COLOR_BLACK,
            ).headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 5),

          Text(
            '@$username',
            textAlign: TextAlign.center,
            style: getTextTheme(
              color: COLOR_GREY,
            ).bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
              color: COLOR_PRIMARY.withOpacity(0.08),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_rounded, size: 16, color: COLOR_PRIMARY),
                const SizedBox(width: 6),
                Text(
                  'Profile',
                  style: getTextTheme(
                    color: COLOR_PRIMARY,
                  ).labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Tap your profile photo to view it or use the camera button to change it.',
            textAlign: TextAlign.center,
            style: getTextTheme(
              color: COLOR_GREY,
            ).bodySmall?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: COLOR_PRIMARY.withOpacity(0.08),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: COLOR_PRIMARY, size: 20),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: getTextTheme(
                  color: COLOR_BLACK,
                ).titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(subtitle, style: getTextTheme(color: COLOR_GREY).bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // INPUT CARD
  // ---------------------------------------------------------------------------

  Widget _buildInputCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // ---------------------------------------------------------------------------
  // PROFILE PREVIEW
  // ---------------------------------------------------------------------------

  Widget _buildPreviewCard() {
    final String description = _descriptionController.text.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: COLOR_PRIMARY.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline_rounded,
              color: COLOR_PRIMARY,
              size: 21,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nameController.text.trim().isEmpty
                      ? 'Your name'
                      : _nameController.text.trim(),
                  style: getTextTheme(
                    color: COLOR_BLACK,
                  ).titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),

                const SizedBox(height: 5),

                Text(
                  description.isEmpty
                      ? 'Your profile description will appear here.'
                      : description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: getTextTheme(
                    color: COLOR_GREY,
                  ).bodySmall?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BOTTOM UPDATE BUTTON
  // ---------------------------------------------------------------------------

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          onPressed: isLoading ? null : editProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: COLOR_PRIMARY,
            disabledBackgroundColor: COLOR_PRIMARY.withOpacity(0.5),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 23,
                  height: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_rounded, size: 21),
                    SizedBox(width: 8),
                    Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // OPEN IMAGE
  // ---------------------------------------------------------------------------

  void _openProfileImage() {
    final imageProvider = _localImageFile != null
        ? FileImage(_localImageFile!)
        : widget.accountDetails['image_url'] != null
        ? NetworkImage(widget.accountDetails['image_url'])
        : null;

    if (imageProvider == null) {
      return;
    }

    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (builder) => ImageViewScreen(
    //       tag: widget.accountDetails['name'] ?? 'profile',
    //       title: widget.accountDetails['name'] ?? 'Profile',
    //       imageProvider: imageProvider!,
    //     ),
    //   ),
    // );
  }

  // ---------------------------------------------------------------------------
  // EDIT IMAGE
  // ---------------------------------------------------------------------------

  void editImage() async {
    final File? image = await getLocalImage(ImageSource.gallery);

    if (image == null || !mounted) {
      return;
    }

    setState(() {
      _localImageFile = image;

      widget.accountDetails['thumbnail_url'] = null;
      widget.accountDetails['image_url'] = null;
    });
  }

  // ---------------------------------------------------------------------------
  // UPDATE PROFILE
  // ---------------------------------------------------------------------------

  void editProfile() async {
    FocusScope.of(context).unfocus();

    final String name = _nameController.text.trim();
    final String description = _descriptionController.text.trim();

    if (name.length <= 2) {
      showAlert(context, 'Invalid!', 'Enter a valid name.');
      return;
    }

    if (description.isEmpty) {
      showAlert(context, 'Invalid!', 'Enter the description.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String? base64;

      if (_localImageFile != null) {
        base64 = await fileToBase64(_localImageFile!);
      }

      final body = {
        "user_id": await getUserId(),
        "base64": base64,
        "name": name,
        "description": description,
      };

      ApiResponse response = await postService(URL_EDIT_PROFILE, body);

      if (!mounted) {
        return;
      }

      if (response.isSuccess && response.body['status'] == 'OK') {
        if (_localImageFile != null) {
          widget.accountDetails['thumbnail_url'] =
              response.body['thumbnail_url'];

          widget.accountDetails['image_url'] = response.body['image_url'];
        }

        widget.accountDetails['name'] = name;
        widget.accountDetails['description'] = description;

        widget.onChange();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 10),
                Text('Profile updated successfully'),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        Navigator.pop(context);
      } else {
        showAlert(
          context,
          response.body['heading'] ?? 'Update Failed',
          response.body['message'] ?? 'Unable to update your profile.',
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      showAlert(
        context,
        'Error',
        'Something went wrong while updating your profile.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}
