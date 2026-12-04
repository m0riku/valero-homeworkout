import 'package:flutter/material.dart';

// Lebar maksimum konten agar tidak terlalu lebar di tablet
const double kMaxContentWidth = 560;

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);

  // Layar pendek, mis. HP kecil 5 inci
  bool get isShortScreen => screenSize.height < 700;
}

// Membatasi lebar konten dan menengahkannya di layar lebar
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

// Column dengan Spacer yang bisa di-scroll di layar pendek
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
