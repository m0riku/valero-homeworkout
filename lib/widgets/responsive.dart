import 'package:flutter/material.dart';

// Max content width so it does not stretch too wide on tablets
const double kMaxContentWidth = 560;

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  // Short screen, e.g. a small 5-inch phone
  bool get isShortScreen => screenSize.height < 700;
}

// Limits content width and centers it using Spacer.
// On phones (width < kMaxContentWidth) the child fills the screen directly.
class ResponsiveBody extends StatelessWidget {
  final Widget child;

  const ResponsiveBody({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= kMaxContentWidth) return child;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            SizedBox(width: kMaxContentWidth, child: child),
            const Spacer(),
          ],
        );
      },
    );
  }
}

// Column with Spacers that stays safe on short screens:
// if the height is not enough, content scrolls and the Spacers shrink to 0.
class ScrollableFillColumn extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  const ScrollableFillColumn({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - padding.vertical,
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
