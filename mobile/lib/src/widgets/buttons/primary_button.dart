import 'package:leancode_app_rating/src/widgets/buttons/button.dart';
import 'package:material_ui/material_ui.dart';

class const PrimaryButton({
  super.key,
  required final String label,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppButton(
      onPressed: onPressed,
      label: label,
      textColor: Colors.white,
      backgroundColor: const Color(0xFF7E17E5),
    );
  }
}
