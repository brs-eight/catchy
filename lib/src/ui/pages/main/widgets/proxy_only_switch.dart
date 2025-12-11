import 'package:catchy/src/ui/pages/main/controllers/homepage/home_page_cubit.dart';
import 'package:catchy/src/ui/widgets/animated_fade_in.dart';
import 'package:catchy/src/ui/widgets/animated_slide_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProxyOnlySwitch extends StatelessWidget {
  final bool proxyOnly;

  const ProxyOnlySwitch({
    super.key,
    required this.proxyOnly,
  });

  @override
  Widget build(BuildContext context) {
    final homePageCubit = context.read<HomePageCubit>();

    return AnimatedSlideIn(
      delay: const Duration(milliseconds: 650),
      child: AnimatedFadeIn(
        delay: const Duration(milliseconds: 700),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'PROXY ONLY MODE',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                _AnimatedSwitch(
                  value: proxyOnly,
                  onChanged: (v) => homePageCubit.updateProxyOnly(v),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _AnimatedSwitch({
    required this.value,
    required this.onChanged,
  });

  @override
  State<_AnimatedSwitch> createState() => _AnimatedSwitchState();
}

class _AnimatedSwitchState extends State<_AnimatedSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    if (widget.value) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_AnimatedSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      if (widget.value) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => widget.onChanged(!widget.value),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Switch(
            value: widget.value,
            onChanged: widget.onChanged,
          );
        },
      ),
    );
  }
}
