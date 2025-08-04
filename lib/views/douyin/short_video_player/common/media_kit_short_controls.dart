/*
 * @Author: wangdazhuang
 * @Date: 2025-01-13 14:52:40
 * @LastEditTime: 2025-03-11 20:00:37
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/douyin/short_video_player/common/media_kit_short_controls.dart
 */

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/methods/video_state.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/widgets/video_controls_theme_data_injector.dart';
import 'package:ai_yi_fan_app/assets/styles.dart';
import 'package:ai_yi_fan_app/utils/color.dart';

import '../../../player/views/av_player_loading.dart';

// ignore: must_be_immutable
class MediaKitShortControls extends StatefulWidget {
  final BuildContext buildContext;
  Size? viewSize;
  Rect? texturePos;
  BuildContext? pageContent;
  String? playerTitle;

  MediaKitShortControls({
    super.key,
    required this.buildContext,
    this.viewSize,
    this.texturePos,
    this.pageContent,
    this.playerTitle,
  });

  @override
  // ignore: library_private_types_in_public_api
  _MediaKitShortControlsState createState() => _MediaKitShortControlsState();
}

class _MediaKitShortControlsState extends State<MediaKitShortControls> {
  // Player get player => controller(context).player;
  Duration _durationPos = const Duration(seconds: 0);
  Duration _currentPos = const Duration(seconds: 0);

  double startPosX = 0;
  double startPosY = 0;
  Size playerBoxSize = Size.zero;

  StreamSubscription<Duration>? _currentPosSubs;

  StreamSubscription? _bufferingStateSubs;
  StreamSubscription<Duration>? _durationSubs;

  bool _isBuffering = true;

  final barHeight = 55.0;
  final barContainerHeight = 35.0;

  final centerSeekBarHeight = 5.0;

  final centerBtnSize = 45.0;
  final thumbSize = 18.0;

  @override
  void didChangeDependencies() {
    _addSubscriptionListeners();
    super.didChangeDependencies();
  }

  ///监听器
  void _addSubscriptionListeners() {
    Player player = controller(context).player;
    // ///当前进度
    _currentPosSubs = player.stream.position.listen((v) {
      if (mounted) {
        setState(() {
          _currentPos = v;
        });
      }
    });

    ///时长
    _durationSubs = player.stream.duration.listen((v) {
      setState(() {
        _durationPos = v;
      });
    });

    ///是否正在缓冲
    _bufferingStateSubs = player.stream.buffering.listen((v) {
      if (mounted) {
        setState(() {
          _isBuffering = v;
        });
      }
    });
  }

  @override
  void dispose() {
    _currentPosSubs?.cancel();
    _durationSubs?.cancel();
    _bufferingStateSubs?.cancel();

    super.dispose();
  }

  void _togglePlayPause() {
    final player = controller(context).player;
    if (player.state.playing) {
      player.pause();
    } else {
      player.play();
    }
    return;
  }

  // 底部左下按钮
  Widget _buildPlayStateBtn() {
    return const Padding(
      padding: EdgeInsets.only(left: 5),
      child: MaterialPlayOrPauseButton(
        iconColor: Colors.white,
        iconSize: 22,
      ),
    );
  }

  ///当前位置
  Widget _buildCurrentTime() {
    // return Padding(
    //   padding: const EdgeInsets.only(right: 5.0, left: 5),
    //   child: Text(
    //     _duration2String(_currentPos),
    //     style: const TextStyle(
    //       fontSize: 14.0,
    //       color: Colors.white,
    //     ),
    //   ),
    // );
    return const MaterialPositionIndicator(
      style: TextStyle(
        fontSize: 14.0,
        color: Colors.white,
      ),
    );
  }

  ///进度条
  Widget _buildSliderBar(BuildContext context) {
    final bottomH = isFullscreen(context)
        ? kIsWeb && Get.width < Get.height
            ? 25.0
            : 15.0
        : 27.0;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 5, left: 5),
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomH),
          child: const MaterialSeekBar(),
        ),
      ),
    );
  }

  ///总时长
  // _buildDuration() {
  //   // logger.d('duration >>>>>>${_duration.inSeconds}');
  //   return Padding(
  //     padding: const EdgeInsets.only(right: 5.0, left: 5),
  //     child: Text(
  //       _duration2String(_durationPos),
  //       style: const TextStyle(
  //         fontSize: 14.0,
  //         color: Colors.white,
  //       ),
  //     ),
  //   );
  // }

  ///全屏按钮
  // _buildFullScreenBtn() {
  //   return IconButton(
  //     icon: const Icon(Icons.fullscreen),
  //     padding: const EdgeInsets.only(left: 5.0, right: 10.0),
  //     color: Colors.white,
  //     splashColor: Colors.transparent,
  //     highlightColor: Colors.transparent,
  //     onPressed: () {
  //       // final context = Get.context!;
  //       // if (isFullscreen(context)) {
  //       //   exitFullscreen(context);
  //       // } else {
  //       //   enterFullscreen(context);
  //       // }
  //     },
  //   );
  // }

  // 底部
  AnimatedOpacity _buildBottomBar(BuildContext context) {
    final isInner = !isFullscreen(context);
    final bottomH = isInner ? 0.0 : MediaQuery.of(context).padding.bottom;
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 400),
      child: Container(
        height: barHeight,
        padding: EdgeInsets.only(bottom: bottomH),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            colors: [
              Color.fromRGBO(0, 0, 0, 0),
              Color.fromRGBO(0, 0, 0, 0.7),
            ],
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // 按钮 - 播放/暂停
            // _buildPlayStateBtn(),
            const SizedBox(width: 10),
            const MaterialPositionIndicator(
              style: TextStyle(
                fontSize: 14.0,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            // 已播放时间
            // _buildCurrentTime(),
            // 播放进度
            _buildSliderBar(context),
            // 总播放时间
            // _buildDuration(),
            const SizedBox(width: 10),
            // 按钮 - 全屏/退出全屏
            // _buildFullScreenBtn(),
            // const MaterialFullscreenButton()
          ],
        ),
      ),
    );
  }

  // 播放器顶部 返回 + 标题
  AnimatedOpacity _buildTopBar(BuildContext context) {
    final isFull = isFullscreen(context);
    final opac = isFull ? 1.0 : 0.0;
    return AnimatedOpacity(
      opacity: opac,
      duration: const Duration(milliseconds: 400),
      child: Container(
        margin: const EdgeInsets.only(top: 15),
        height: 44.0,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 25,
                color: COLOR.white,
              ),
              color: Colors.white,
              padding: const EdgeInsets.only(left: 10.0, right: 10.0),
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onPressed: () {
                if (isFullscreen(context)) {
                  exitFullscreen(context);
                } else {
                  Get.back();
                }
              },
            ),
            Text(
              widget.playerTitle ?? '',
              textAlign: TextAlign.left,
              style: kTextStyle(
                Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          ],
        ),
      ),
    );
  }

// 暂停 + 播放
  _buildPlayPauseBtn() {
    return MaterialPlayOrPauseButton(
        iconSize: centerBtnSize, iconColor: Colors.white);
  }

  ///快退快进
  _forwardOrBackAction(bool back, BuildContext _) async {
    final player = controller(_).player;
    var current = _currentPos.inSeconds;
    if (back) {
      ///快退
      current = current - 10;
      if (current < 0) current = 0;
      await player.seek(Duration(seconds: current));
    } else {
      ///快进
      current = current + 10;
      if (current > _durationPos.inSeconds && _durationPos != Duration.zero) {
        current = _durationPos.inSeconds;
      }
      await player.seek(Duration(seconds: current));
    }
  }

//快退
  _buildBack10Btn(BuildContext _) {
    return MaterialCustomButton(
      onPressed: () => _forwardOrBackAction(true, _),
      icon: Icon(
        Icons.replay_10_outlined,
        color: Colors.white,
        size: centerBtnSize,
      ),
      iconSize: centerBtnSize,
    );
  }

  ///快进
  _buildForward10Btn(BuildContext _) {
    return MaterialCustomButton(
      onPressed: () => _forwardOrBackAction(false, _),
      icon: Icon(
        Icons.forward_10_outlined,
        color: Colors.white,
        size: centerBtnSize,
      ),
      iconSize: centerBtnSize,
    );
  }

  // 居中按钮
  Widget _buildCenterBtns(BuildContext _) {
    return Container(
      color: Colors.transparent,
      height: double.infinity,
      width: double.infinity,
      child: Center(
        child: _currentPos.inMilliseconds > 0
            ? AnimatedOpacity(
                opacity: 0.7,
                duration: const Duration(milliseconds: 400),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildBack10Btn(_),
                    const SizedBox(width: 20),
                    _buildPlayPauseBtn(),
                    const SizedBox(width: 20),
                    _buildForward10Btn(_),
                  ],
                ),
              )
            : const AvPlayerLoading(),
      ),
    );
  }

  ///中间
  _buildCenterBox(BuildContext context) {
    if (isFullscreen(context)) return const Expanded(child: SizedBox.shrink());
    // 中间按钮
    return Expanded(
      child: GestureDetector(
        onTap: () => _togglePlayPause(),
        child: SizedBox(
          child: Stack(
            children: <Widget>[
              Visibility(
                visible: _isBuffering,
                child: const Align(
                  alignment: Alignment.center,
                  child: AvPlayerLoading(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Rect rect = isFullscreen(context)
        ? Rect.fromLTWH(
            0,
            0,
            Get.width,
            Get.height,
          )
        : Rect.fromLTRB(
            max(0.0, widget.texturePos?.left ?? 0),
            max(0.0, widget.texturePos?.top ?? 0),
            min(widget.viewSize?.width ?? 0, widget.texturePos?.right ?? 0),
            min(widget.viewSize?.height ?? 0, widget.texturePos?.bottom ?? 0),
          );

    return VideoControlsThemeDataInjector(
      child: SizedBox.fromSize(
        size: Size(rect.width, rect.height),
        child: GestureDetector(
          onTap: _togglePlayPause,
          child: AbsorbPointer(
            absorbing: false,
            child: Stack(
              children: [
                Column(
                  children: <Widget>[
                    // 播放器顶部控制器
                    _buildTopBar(context),
                    //中间
                    _buildCenterBox(context),
                    // 播放器底部控制器
                    _buildBottomBar(context),
                    const SizedBox(height: 25),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
