import 'dart:async';

import 'package:flutter/material.dart';

/// Rebuild setiap detik sampai [target] tercapai.
/// Contoh: timer reservasi tiket, batas pembayaran, countdown konser.
class CountdownBuilder extends StatefulWidget {
  const CountdownBuilder({
    super.key,
    required this.target,
    required this.builder,
    this.onFinished,
  });

  final DateTime target;
  final Widget Function(BuildContext context, Duration remaining) builder;
  final VoidCallback? onFinished;

  @override
  State<CountdownBuilder> createState() => _CountdownBuilderState();
}

class _CountdownBuilderState extends State<CountdownBuilder> {
  Timer? _timer;
  late Duration _remaining;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(covariant CountdownBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) {
      _finished = false;
      _tick();
    }
  }

  void _tick() {
    final r = widget.target.difference(DateTime.now());
    final remaining = r.isNegative ? Duration.zero : r;
    if (mounted) setState(() => _remaining = remaining);
    if (remaining == Duration.zero && !_finished) {
      _finished = true;
      widget.onFinished?.call();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _remaining);
}
