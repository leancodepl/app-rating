import 'package:material_ui/material_ui.dart';

class const AppProgressIndicator({super.key, final double size = 32})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(),
    );
  }
}

class const AppLoadingOverlay({
  super.key,
  final double? size,
  required final bool isLoading,
  final Widget? child,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: isLoading ? 0.2 : 1,
          child: AbsorbPointer(absorbing: isLoading, child: child),
        ),
        if (isLoading) const AppProgressIndicator(),
      ],
    );
  }
}
