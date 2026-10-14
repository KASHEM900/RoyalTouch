import 'package:flutter/material.dart';
import 'package:royal_next_app/widgets/backgrounds/bg_animated_no_blur.dart';

class BackgroundCard extends StatefulWidget {
  // final double height;
  // final Gradient bgGradientAnimated;
  // final Gradient bgGradientOriginal;
  // final int pageIndex;
  final EdgeInsetsGeometry padding;
  const BackgroundCard({
    Key? key,
    // required this.height,
    // required this.bgGradientOriginal,
    required this.padding,
    // required this.bgGradientAnimated,
    // required this.pageIndex,
  }) : super(key: key);

  @override
  State<BackgroundCard> createState() => _BackgroundCardState();
}

class _BackgroundCardState extends State<BackgroundCard> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.padding,
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: const BorderRadius.all(
            Radius.circular(10),
          ),
        ),
        child: Stack(
          children: [
            BGAnimatedNotBlured(
              background: Theme.of(context).colorScheme.secondary,
              alignment: Alignment.topLeft,
            ),
            Container(
              constraints: const BoxConstraints.expand(),
              color: Theme.of(context)
                  .colorScheme
                  .secondary
                  .withAlpha(77), // 0.3 opacity equivalent
            )
          ],
        ),
      ),
    );
  }
}
