
import 'dart:async';

import 'package:flutter/material.dart';

class AnimatedImage extends StatefulWidget {
  final Widget child;
  const AnimatedImage({
    super.key,
    required this.child,
  });
  @override
  State<AnimatedImage> createState() => _AnimatedImageState();
}

class _AnimatedImageState extends State<AnimatedImage> {
  double position_top = 0;
  Timer? timer;

  @override
  void initState() {
    timer = Timer.periodic(const Duration(milliseconds: 4000), tick);
    Future.delayed(const Duration(milliseconds: 5))
        .then((value) => tick(value));
    super.initState();
  }

  void tick(_) {
    setState(() {
      position_top = position_top == 0 ? 30 : 0;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 3500),
      curve: Curves.easeInOut,
      top: position_top,
      left: 0,
      right: 0,
      bottom: 0,
      child: widget.child,
    );
  }
}