import 'package:flutter/material.dart';
import 'package:job/constants/theme_constant.dart';
import 'package:job/modals/skill_modal.dart';
import 'package:job/pages/dashboard/problem/add_requirement_screen.dart';

Future<SkillModal?> addSkillFromMaster(BuildContext context) async {
  var skill = await Navigator.push<SkillModal>(
    context,
    MaterialPageRoute(builder: (builder) => AddRequirementScreen()),
  );

  return skill;
}


Future<bool?> questionDialog(
  BuildContext context,
  String title,
  String message, {
  String okName = "Ok",
  String cancelName = "Cancel",
  VoidCallback? okClicked,
  IconData icon = Icons.help_outline_rounded,
  Color accentColor = const Color(0xFF1976D2),
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        title: Column(
          children: [
            Container(
              height: 62,
              width: 62,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 32),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF202B3C),
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Color(0xFF737D8C),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF596579),
                    side: const BorderSide(color: Color(0xFFE0E5EC)),
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    cancelName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                    okClicked?.call();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    okName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}

Widget statusBadge(String status) {
  final completed = status.toLowerCase() == 'completed';

  return Container(
    constraints: const BoxConstraints(maxWidth: 145),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: completed ? const Color(0xFFE6F5EA) : const Color(0xFFEAF3FF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        color: completed ? const Color(0xFF218747) : ThemeColor.primaryBlue,
      ),
    ),
  );
}

