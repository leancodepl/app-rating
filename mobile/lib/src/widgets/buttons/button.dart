import 'package:leancode_app_rating/src/widgets/common/text_styles.dart';
import 'package:material_ui/material_ui.dart';

class const AppButton({
  super.key,
  required final String label,
  required final VoidCallback? onPressed,
  required final Color backgroundColor,
  required final Color textColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(8));
    const duration = Duration(milliseconds: 120);

    return AnimatedOpacity(
      duration: duration,
      opacity: onPressed != null ? 1 : 0.5,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            customBorder: const RoundedRectangleBorder(
              borderRadius: borderRadius,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: Text(label, style: buttonTextStyle(textColor)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
