/*
 * @Author: wangdazhuang
 * @Date: 2024-08-19 11:56:27
 * @LastEditors: wdz
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/player/controllers/video_play_controller.dart
 */

import 'dart:async';
import 'dart:math';
import 'package:ai_yi_fan_app/components/announcement/announcement.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:ai_yi_fan_app/components/common_permission_alert.dart';
import 'package:ai_yi_fan_app/http/api/api.dart';
import 'package:ai_yi_fan_app/env/environment_service.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/advertisements/ad_resp_model.dart';
import 'package:ai_yi_fan_app/model/play/cdn_model.dart';
import 'package:ai_yi_fan_app/model/play/video_detail_model.dart';
import 'package:ai_yi_fan_app/services/user_service.dart';
import 'package:ai_yi_fan_app/utils/enum.dart';
import 'package:ai_yi_fan_app/utils/initAdvertisementInfo.dart';
import 'package:ai_yi_fan_app/utils/logger.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../model/video_base_model.dart';
import '../../../routes/routes.dart';

class VideoPlayController extends GetxController with StateMixin {
  static const aspRatio = 400 / 236.0;
  static double get videoH => Get.width / aspRatio;

  bool _requesting = false;
  bool playerInitialized = false;

  VideoDetail currentVideo = VideoDetail.fromJson({});
  List<VideoBaseModel> guessLikeItems = List<VideoBaseModel>.of([]);

  List<CdnRsp> lines = [];
  final us = Get.find<UserService>();
  bool showTip = false;
  bool isCollect = false;
  static const permissionDialogTag = 'videoplayerrrrrr';

  VideoController? playerVC;
  Player? player;
  String currentLindId = '';

  StreamSubscription<bool>? _completePosSubs;
  StreamSubscription<bool>? _playingSubs;

  ///左下角倒计时广告
  int markAdTimerCount = 0;
  bool showMarkAd = false;
  Timer? markAdTimer;
  var markAd = initWeightAdvertisementInfo(AdPlaceNameEnum.PLAY_MARK);

  ///全屏倒计时广告
  int fullAdTimerCount = 0;
  bool showFullAd = false;
  Timer? fullAdTimer;
  var fullAd = initWeightAdvertisementInfo(AdPlaceNameEnum.PLAY_WIDGET);

  ///暂停广告
  AdvertisementInfos? stopAd;
  bool showStopAd = false;

  ///左下角小图标广告
  void resetleftBottomAd() {
    markAdTimer?.cancel();
    showMarkAd = false;
    markAd = initWeightAdvertisementInfo(AdPlaceNameEnum.PLAY_MARK);
    if (markAd != null) {
      markAdTimerCount = markAd!.minStaySecond ?? 15;
    }
  }

  ///左下角倒计时
  _leftBottomAdCountDown() {
    if (markAd == null || !showMarkAd) return;
    markAdTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (markAdTimerCount > 0) {
          markAdTimerCount -= 1;
        } else {
          timer.cancel();
        }
        _updateUI();
      },
    );
  }

  ///重置全屏广告
  void resetlFullAd() {
    fullAdTimer?.cancel();
    showFullAd = false;
    fullAd = initWeightAdvertisementInfo(AdPlaceNameEnum.PLAY_WIDGET);
    if (fullAd != null) {
      fullAdTimerCount = fullAd!.minStaySecond ?? 15;
      showFullAd = true;
    }
  }

  ///全屏广告倒计时
  _fullAdCountDown() {
    if (fullAd == null || !showFullAd) return;
    fullAdTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (fullAdTimerCount > 0) {
          fullAdTimerCount -= 1;
        } else {
          fullAdTimer?.cancel();
        }
        _updateUI();
      },
    );
  }

  ///刷新
  void _updateUI() => update();

  ///暂停广告
  void resetStopAd() {
    final items = initSequenceAdvertisementInfo(AdPlaceNameEnum.VIDEO_PAUSED);
    if (items.isNotEmpty) {
      final randomIndex = Random().nextInt(items.length);
      stopAd = items[randomIndex];
    }
  }

  ///切换暂停广告
  setShowStopAd(bool v) {
    showStopAd = v;
    _updateUI();
  }

  @override
  void onInit() {
    showAllEntranceAds(
        justBullet: true,
        dismissAction: () {
          us.updateAPIAssetsInfo();
          final id = int.tryParse(Get.parameters['id'] ?? '') ?? 0;
          fetchVideoDetailById(id);
          getAllLines();
        });
    super.onInit();
  }

  ///切换播放源
  fetchVideoDetailById(int videoId) async {
    change(null, status: RxStatus.loading());
    if (_requesting) return;
    _requesting = true;
    resetleftBottomAd();
    resetStopAd();
    resetlFullAd();
    final resp = await Api.fetchVideoDetailById(videoId: videoId);
    change(null, status: RxStatus.success());
    _requesting = false;
    if (resp == null) return;
    currentVideo = resp;
    currentLindId = currentVideo.cdnRes?.id ?? '';
    _updateUI();
    _changePlayPath(resp.playerPath);
    _getGuessLikeList(videoId: videoId);
  }

  ///更换播放源
  _changePlayPath(String videoURL) async {
    _resetAll();
    if (player == null) {
      _initPlayController(videoURL);
    } else {
      await _reportHistory();
      await player?.pause();
      await player?.stop();
      player?.open(Media(videoURL), play: !showFullAd);
    }
    playerInitialized = true;
    _fullAdCountDown();
  }

  void _resetAll() {
    resetleftBottomAd();
    resetStopAd();
    resetlFullAd();
    playerInitialized = false;
    showTip = false;
  }

  ///初始化播放器
  _initPlayController(String videoURL) {
    logger.d("playPath:>>>>$videoURL");
    const config = PlayerConfiguration(muted: false, title: '', osc: true);
    player = Player(configuration: config);
    playerVC = VideoController(player!,
        configuration: VideoControllerConfiguration(
          enableHardwareAcceleration: !GetPlatform.isAndroid,
        ));
    player!.open(Media(videoURL), play: !showFullAd);
    _addVideoListeners();
  }

  ///添加监听器
  void _addVideoListeners() {
    ///是否正在播放
    _playingSubs = player!.stream.playing.listen((event) {
      if (event) {
        ///正在播放
        if (!showMarkAd && markAdTimerCount > 0) {
          showMarkAd = true;
          _leftBottomAdCountDown();
        }
        if (showStopAd) {
          setShowStopAd(false);
        }
      } else {
        ///暂停了
        if (!showStopAd && player!.state.position.inMilliseconds > 0) {
          setShowStopAd(true);
        }
      }
    });

    ///播放完成
    _completePosSubs = player!.stream.completed.listen((event) {
      if (event) {
        if (currentVideo.canWatch == false) {
          showTip = true;
          _updateUI();
        }
      }
    });
  }

  ///卸载定时器和监听器
  void _unLoadSubscriptions() {
    markAdTimer?.cancel();
    fullAdTimer?.cancel();
    _playingSubs?.cancel();
    _completePosSubs?.cancel();
  }

  @override
  void onClose() {
    _unLoadSubscriptions();
    _reportHistory();
    logger.d("destroy called,release memory!");
    player?.dispose();
    super.onClose();
  }

  ///切换线路
  void changeLine(CdnRsp resp) {
    currentLindId = resp.id ?? '';
    _changePlayPath(
      Environment.buildAuthPlayUrlString(
        videoUrl: currentVideo.videoUrl,
        authKey: currentVideo.authKey,
        id: resp.id,
      ),
    );
  }

  ///业务操作接口处理

  ///猜你喜欢
  Future _getGuessLikeList({required int videoId}) async {
    final items = await Api.fetchGuessLikeVideoList(videoId: videoId);
    if (items != null) {
      guessLikeItems = items;
      _updateUI();
    }
  }

  //点赞
  Future likeAction() async {
    if (_requesting) {
      return;
    }
    _requesting = true;
    try {
      await httpInstance.post(
          url: currentVideo.like! ? 'video/cancelLike' : 'video/like',
          body: {"videoId": currentVideo.videoId!});
      _requesting = false;
      currentVideo.like = !currentVideo.like!;
      currentVideo.fakeLikes = currentVideo.like!
          ? currentVideo.fakeLikes! + 1
          : currentVideo.fakeLikes! - 1;
      _updateUI();
    } catch (_) {
      _requesting = false;
    }
  }

  /// 购买
  Future buyAction() async {
    if (us.assets.gold! < currentVideo.price!) {
      permission_alert(
        Get.context!,
        desc: "余额不足,请前往充值",
        oktitle: "去充值",
        okAction: () {
          Get.toWallet();
        },
      );
      return;
    }
    if (_requesting) return;
    SmartDialog.showLoading(msg: "购买中...", alignment: Alignment.center);
    try {
      _requesting = true;
      final _ = await httpInstance.post(
          url: "tran/pur/video", body: {"videoId": currentVideo.videoId!});
      _requesting = false;
      currentVideo.canWatch = true;
      showTip = false;
      SmartDialog.showToast("购买成功!", alignment: Alignment.center);
      fetchVideoDetailById(currentVideo.videoId!);
      us.updateAPIAssetsInfo();
    } catch (_) {
      _requesting = false;
      SmartDialog.dismiss();
    }
  }

  /// 获取全部的线路
  Future getAllLines() async {
    final rsp = await Api.fetchCdnLines();
    if (rsp != null) {
      lines = rsp;
      _updateUI();
    }
  }

  ///上报观影记录
  _reportHistory() async {
    if (player == null) return;
    if (!playerInitialized) return;
    if (currentVideo.canWatch == false) return;
    final currentSeconds = player!.state.position.inSeconds;
    if (currentSeconds < 5) return;
    //上报
    await Api.uploadWatchRc(
        duration: currentVideo.playTime ?? 0,
        lookType: _lookType(),
        videoId: currentVideo.videoId ?? 0,
        progress: currentSeconds);
  }

  ///观看方式 1:免费次数 2：vip观看 3： 金币观看 4：试看
  int _lookType() {
    /////视频类型：0-普通视频 1-VIP视频 2-付费视频
    int n = currentVideo.videoType!;
    switch (n) {
      case 0:
        return 1;
      case 1:
        return 2;
      case 2:
        return 3;
      default:
        return 0;
    }
  }
}
