import 'package:flutter/widgets.dart';
import 'package:leancode_app_rating/src/widgets/buttons/button.dart';

class const SecondaryButton({
  super.key,
  required final String label,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onPressed,
      label: label,
      textColor: const Color(0xFF7E17E5),
      backgroundColor: const Color(0xFFF2E8FD),
    );
  }
}
