/*
 * @Author: wangdazhuang
 * @Date: 2025-03-14 19:24:55
 * @LastEditTime: 2025-03-15 10:48:41
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/live/live_play_page_controller.dart
 */
import 'dart:async';

import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:ai_yi_fan_app/components/diolog/loading/loading_view.dart';
import 'package:ai_yi_fan_app/model/advertisements/ad_resp_model.dart';
import 'package:ai_yi_fan_app/model/lives_model.dart';
import 'package:ai_yi_fan_app/services/user_service.dart';
import 'package:ai_yi_fan_app/utils/enum.dart';
import 'package:ai_yi_fan_app/utils/initAdvertisementInfo.dart';

import '../../http/api/api.dart';
import '../../utils/logger.dart';

class LivePlayPageController extends GetxController with StateMixin {
  List<AdvertisementInfos> liveAds = [];

  RxList<Girls> hotList = <Girls>[].obs;
  Rx<Girls> model = Girls.fromJson({}).obs;

  ///播放器相关
  RxBool playerInitialized = false.obs;
  VideoController? playerVC;
  Player? player;
  StreamSubscription<Duration>? _currentPosSubs;
  RxBool showPermissionUI = false.obs;

  Timer? hotTimer;
  @override
  void onClose() {
    _currentPosSubs?.cancel();
    player?.dispose();
    hotTimer?.cancel();
    super.onClose();
  }

  @override
  void onInit() {
    change(null, status: RxStatus.loading());
    final m = Get.arguments;
    assert(m != null && m is Girls, 'live girl can not be null!');
    _fetchHotList();
    liveAds = initSequenceAdvertisementInfo(AdPlaceNameEnum.LIVE_STREAM);
    model.value = m;
    change(null, status: RxStatus.success());
    changeLiveHost(m);

    hotTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _fetchHotList();
    });
    super.onInit();
  }

  _resetBeforePlay() {
    if (playerInitialized.value) {
      playerInitialized.value = false;
    }
    if (showPermissionUI.value) {
      showPermissionUI.value = false;
    }
    update();
  }

  changeLiveHost(Girls newModel) async {
    if (newModel.hlsPlaylist == null) return;
    if (newModel.hlsPlaylist!.isEmpty) return;
    model.value = newModel;
    _fetchHotList();
    final playPath = model.value.hlsPlaylist!;
    _resetBeforePlay();
    if (player == null) {
      _initPlayController(playPath);
    } else {
      ///
      await LoadingView.singleton.wrap(
          context: Get.context!,
          asyncFunction: () async {
            await player?.stop();
            await player?.open(Media(playPath), play: true);
          });
      playerInitialized.value = true;
      _addVideoListeners();
    }
  }

  ///初始化播放器
  _initPlayController(String videoURL) {
    final config = PlayerConfiguration(
      muted: false,
      title: '',
      osc: true,
      ready: () {
        playerInitialized.value = true;
        update();
      },
    );
    player = Player(configuration: config);
    playerVC = VideoController(player!,
        configuration: VideoControllerConfiguration(
          enableHardwareAcceleration: !GetPlatform.isAndroid,
        ));
    player!.open(
      Media(videoURL),
      play: true,
    );
    _addVideoListeners();
  }

  ///添加监听器
  void _addVideoListeners() {
    ///当前进度信息
    _currentPosSubs = player!.stream.position.listen((event) {
      if (Get.find<UserService>().user.liveVip == false &&
          event.inSeconds >= 3 &&
          !showPermissionUI.value) {
        showPermissionUI.value = true;
        update();
        player?.pause();
      }
    });
  }

  ///热门直播视频
  _fetchHotList() async {
    logger.d('刷新热门直播视频>>>>');
    LivesModel? resp = await Api.getLivesData(isHot: true);
    if (resp != null) {
      hotList.value.assignAll(resp.girls ?? []);
      update();
    }
  }
}
