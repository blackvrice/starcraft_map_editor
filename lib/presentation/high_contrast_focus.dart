import 'package:flutter/material.dart';

/// Keep the child mounted when Windows contrast changes during traversal.
class HighContrastFocus extends StatelessWidget {
  const HighContrastFocus({
    required this.child,
    required this.selected,
    super.key,
  });

  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    includeSemantics: false,
    child: Builder(
      builder: (context) {
        final show =
            MediaQuery.highContrastOf(context) && Focus.of(context).hasFocus;
        return DecoratedBox(
          key: const Key('contrast-focus-outline'),
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: show
                ? Border.all(
                    color: selected ? Colors.black : Colors.yellow,
                    width: 3,
                  )
                : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: child,
        );
      },
    ),
  );
}
