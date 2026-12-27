import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:media_kit_video/media_kit_video.dart';

// ignore: camel_case_types
typedef simpleVideo = SimpleVideo;

class SimpleVideo extends StatefulWidget {
  final VideoController controller;
  final double? aspectRatio;
  final FilterQuality filterQuality;

  const SimpleVideo({
    super.key,
    required this.controller,
    this.aspectRatio,
    this.filterQuality = FilterQuality.low,
  });

  @override
  State<SimpleVideo> createState() => SimpleVideoState();
}

class SimpleVideoState extends State<SimpleVideo> {
  late double _devicePixelRatio;
  late bool _visible =
      widget.controller.player.state.width > 0 &&
      widget.controller.player.state.height > 0;

  late final StreamSubscription<(int, int)> _subscription;

  @override
  void initState() {
    super.initState();
    // --------------------------------------------------
    // Do not show the video frame until width & height are available.
    _subscription = widget.controller.player.stream.size.listen((value) {
      final visible = value.$1 > 0 && value.$2 > 0;
      if (_visible != visible) {
        setState(() => _visible = visible);
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  }

  @override
  Widget build(BuildContext context) {
    final ctr = widget.controller;
    return ListenableBuilder(
      listenable: Listenable.merge([ctr.id, ctr.size]),
      builder: (context, _) {
        final id = ctr.id.value;
        final size = ctr.size.value;
        if (id != null && size != null && _visible) {
          final width = size.$1.toDouble();
          final height = size.$2.toDouble();
          return SizedBox(
            width: widget.aspectRatio == null
                ? width / _devicePixelRatio
                : height / _devicePixelRatio * widget.aspectRatio!,
            height: height / _devicePixelRatio,
            child: Texture(textureId: id, filterQuality: widget.filterQuality),
          );
        }
        return const SizedBox();
      },
    );
  }
}
