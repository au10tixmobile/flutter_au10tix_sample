// ignore_for_file: use_key_in_widget_constructors, must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

class Au10tixCameraView extends StatefulWidget {
  double? height;
  double? width;
  Future<void> Function() featureHandlerFn;
  String viewType;
  bool withOverlay;
  Color overlayColor;

  Au10tixCameraView({
    this.width,
    this.height,
    required this.featureHandlerFn,
    required this.viewType,
    this.withOverlay = true,
    this.overlayColor = Colors.black,
  });

  @override
  State<Au10tixCameraView> createState() => _Au10tixCameraViewState();
}

class _Au10tixCameraViewState extends State<Au10tixCameraView> {
  void _onPlatformViewCreated(int id) {
    Future.delayed(const Duration(milliseconds: 500), () {
      widget.featureHandlerFn();
      Future.delayed(const Duration(seconds: 1), () {
        updateOverlayWidget();
      });
    });
  }

  final GlobalKey<_CameraOverlayState> widgetToRenderKey =
      GlobalKey<_CameraOverlayState>();

  void updateOverlayWidget() {
    widgetToRenderKey.currentState?.hideOverlay();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.width == null) {
      final size = MediaQuery.of(context).size;
      widget.width = size.width;
      widget.height = widget.width! / (3 / 4);
    }
    Map<String, dynamic> creationParams = <String, dynamic>{
      "width": widget.width,
      "height": widget.height
    };

    return Stack(children: [
      SizedBox(
        height: widget.height,
        width: widget.width,
        child: Platform.isAndroid
            ? PlatformViewLink(
                viewType: widget.viewType,
                surfaceFactory: (
                  BuildContext context,
                  PlatformViewController controller,
                ) {
                  return AndroidViewSurface(
                    controller: controller as AndroidViewController,
                    gestureRecognizers: const <Factory<
                        OneSequenceGestureRecognizer>>{},
                    hitTestBehavior: PlatformViewHitTestBehavior.opaque,
                  );
                },
                onCreatePlatformView: (PlatformViewCreationParams params) {
                  final AndroidViewController controller =
                      PlatformViewsService.initExpensiveAndroidView(
                    id: params.id,
                    viewType: widget.viewType,
                    layoutDirection: TextDirection.ltr,
                    creationParams: creationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    onFocus: () => params.onFocusChanged(true),
                  );
                  controller.addOnPlatformViewCreatedListener(
                    params.onPlatformViewCreated,
                  );
                  controller.addOnPlatformViewCreatedListener(
                    _onPlatformViewCreated,
                  );
                  return controller;
                },
              )
            : UiKitView(
                viewType: widget.viewType,
                layoutDirection: TextDirection.ltr,
                creationParams: creationParams,
                creationParamsCodec: const StandardMessageCodec(),
                onPlatformViewCreated: _onPlatformViewCreated,
              ),
      ),
      if (widget.withOverlay)
        CameraOverlay(
          key: widgetToRenderKey,
          overlayColor: widget.overlayColor,
        ),
    ]);
  }
}

class CameraOverlay extends StatefulWidget {
  Color overlayColor;
  CameraOverlay({super.key, this.overlayColor = Colors.black});

  @override
  State<CameraOverlay> createState() => _CameraOverlayState();
}

class _CameraOverlayState extends State<CameraOverlay> {
  bool _isReady = true;

  void hideOverlay() {
    setState(() {
      _isReady = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: _isReady,
      child: Positioned.fill(
        child: Container(
          color: widget.overlayColor,
        ),
      ),
    );
  }
}
