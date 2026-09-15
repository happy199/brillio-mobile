import 'package:flutter/material.dart';

class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> {
  int activeDot = 0;

  @override
  void initState() {
    super.initState();

    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 400));

      if (mounted) {
        setState(() {
          activeDot = (activeDot + 1) % 3;
        });
      }

      return true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = activeDot == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: isActive ? 12 : 8,
          height: isActive ? 12 : 8,
          decoration: const BoxDecoration(
            color: Color(0x66FFFFFF),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}