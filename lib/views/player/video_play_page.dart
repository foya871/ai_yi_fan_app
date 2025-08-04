/*
 * @Author: wangdazhuang
 * @Date: 2024-08-19 11:55:58
 * @LastEditTime: 2025-03-11 18:53:23
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/player/video_play_page.dart
 */
import 'dart:async';

import 'package:ai_yi_fan_app/views/player/views/start_full_ad.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:ai_yi_fan_app/assets/styles.dart';
import 'package:ai_yi_fan_app/components/easy_button.dart';
import 'package:ai_yi_fan_app/components/grid_view/heighted_grid_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/model/play/cdn_model.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/ad_jump.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:ai_yi_fan_app/utils/logger.dart';
import 'package:ai_yi_fan_app/utils/utils.dart';
import 'package:ai_yi_fan_app/views/player/controllers/video_play_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/views/player/views/download_ad.dart';
import 'package:tuple/tuple.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../utils/enum.dart';
import 'views/av_player_loading.dart';
import 'views/common_ad.dart';
import 'views/media_kit_custom_controls.dart' as custom;
import 'views/stop_ad.dart';

class VideoPlayPage extends StatelessWidget {
  const VideoPlayPage({super.key});

  _buildPlayer(VideoPlayController _, BuildContext context) {
    final unInitialized = !_.playerInitialized || _.player == null;
    if (unInitialized) return const AvPlayerLoading();
    final videoH = VideoPlayController.videoH;
    final themColor = COLOR.playerThemColor;
    final key = Key('${_.currentVideo.videoId ?? 0}');
    final themeData = MaterialVideoControlsThemeData(
      seekBarPositionColor: themColor,
      seekBarThumbColor: themColor,
      seekBarAlignment: Alignment.center,
      bufferingIndicatorBuilder: (_) => const AvPlayerLoading(),
    );
    final controls = MaterialVideoControlsTheme(
      normal: themeData,
      fullscreen: themeData,
      child: custom.MediaKitCustomControls(
        buildContext: context,
        viewSize: Size(Get.width, videoH),
        texturePos: Rect.fromLTWH(0, 0, Get.width, videoH),
      ),
    );

    final h = MediaQuery.of(context).size.height;
    return Video(
      width: double.infinity,
      height: isFullscreen(context) ? h : VideoPlayController.videoH,
      key: key,
      controller: _.playerVC!,
      controls: (videoState) => controls,
      onEnterFullscreen: () async {
        _autoplayAction(_, context);
      },
      onExitFullscreen: () async {
        _autoplayAction(_, context);
      },
    );
  }

  void btnFunction(bool isVip, [VideoPlayController? _]) {
    if (isVip) {
      if (_ != null) {
        Get.toVip();
      } else {
        Get.toShare();
      }
    } else {
      if (_ != null) {
        _.buyAction();
      } else {
        Get.toVip();
      }
    }
  }

  _buildBtns(VideoPlayController _) {
    var isVipVideo = _.currentVideo.reasonType == VideoReasonTypeValueEnum.VIP;
    final bgColor = COLOR.playerThemColor;
    const txtColor = COLOR.black;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 7.w),
          decoration: BoxDecoration(
              color: bgColor, borderRadius: BorderRadius.circular(18.w)),
          child: Text(
            isVipVideo ? '邀请好友' : '上传视频',
            style: TextStyle(color: txtColor, fontSize: 16.w),
          ),
        ).onTap(() {
          btnFunction(isVipVideo);
        }),
        20.w.horizontalSpace,
        Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 7.w),
          decoration: BoxDecoration(
              color: bgColor, borderRadius: BorderRadius.circular(18.w)),
          child: Text(
            isVipVideo ? '开通会员' : '${_.currentVideo.price}金币购买',
            style: TextStyle(color: txtColor, fontSize: 16.w),
          ),
        ).onTap(() {
          btnFunction(isVipVideo, _);
        })
      ],
    );
  }

  _buildPermission(VideoPlayController _) {
    if (_.showTip) {
      final isPay =
          _.currentVideo.reasonType == VideoReasonTypeValueEnum.NeedPay;
      final title = isPay ? '此视频为金币视频' : '试看结束';
      final tip = isPay ? '购买即可观看完整版' : '分享或开通会员观看完整版';
      return Positioned.fill(
          child: Stack(
        children: [
          Container(
            color: const Color.fromRGBO(0, 0, 0, 0.6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title,
                    style: TextStyle(fontSize: 16.w, color: Colors.white)),
                Text(tip,
                    style: TextStyle(
                        fontSize: 18.w,
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
                20.w.verticalSpace,
                _buildBtns(_)
              ],
            ),
          ),
          Positioned(
              top: 24,
              left: 12,
              child: const Icon(
                Icons.arrow_back_ios,
                size: 25,
                color: COLOR.white,
              ).onTap(Get.back))
        ],
      ));
    }
    return const SizedBox.shrink();
  }

  Widget _buildPlayAdMark(VideoPlayController _) {
    final hasAd = _.playerInitialized &&
        _.markAd != null &&
        _.markAd!.adImage != null &&
        _.markAd!.adImage!.isNotEmpty &&
        _.showMarkAd &&
        _.markAdTimerCount > 0;
    final size = Size(30.w, 30.w);
    final adSize = Size(160.w, 32.w);
    return Visibility(
      visible: hasAd,
      child: Positioned(
        left: 12.w,
        bottom: kIsWeb ? 10.w : 35.w,
        width: adSize.width + size.height / 2,
        height: adSize.height + size.height / 2,
        child: (_.markAd != null &&
                _.markAd!.adImage != null &&
                _.markAd!.adImage!.isNotEmpty)
            ? Stack(
                children: [
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: ImageView(
                      src: _.markAd!.adImage ?? '',
                      fit: BoxFit.fill,
                      width: adSize.width,
                      height: adSize.height,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: size.width,
                      height: size.height,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: const Color.fromRGBO(0, 0, 0, 0.6),
                          borderRadius:
                              BorderRadius.circular(size.height / 2.0)),
                      child: Text(
                        '${_.markAdTimerCount}',
                        style: kTextStyle(Colors.white, fontsize: 12.w),
                      ),
                    ),
                  ),
                ],
              ).onTap(() {
                kAdjump(_.markAd, _.markAd!.adId);
              })
            : const SizedBox.shrink(),
      ),
    );
  }

  void _visibleAction(VisibilityInfo info) {
    if (info.visibleFraction == 1) {
    } else if (info.visibleFraction == 0.0) {
      /// push了或者销毁了
      final isLive = Get.isRegistered<VideoPlayController>() ||
          Get.isPrepared<VideoPlayController>();
      if (isLive) {
        ///暂停
        final _ = Get.find<VideoPlayController>();
        _.player?.pause();
      }
    }
  }

  ///顶部播放器
  _buildPlayerView(VideoPlayController _, BuildContext context) {
    return SizedBox(
      height: VideoPlayController.videoH,
      child: Stack(
        children: [
          _buildPlayer(_, context),
          _buildPermission(_),
          _buildPlayAdMark(_),
          StopAd(vc: _),
          StartFullAd(vc: _),
        ],
      ),
    );
  }

  ///点赞按钮
  _buildLikeBtn(VideoPlayController _) {
    return Expanded(
        child: EasyButton.child(
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            _.currentVideo.like == true
                ? AppImagePath.player_like_y
                : AppImagePath.player_like,
            width: 18.w,
            height: 18.w,
          ),
          5.w.horizontalSpace,
          Text(
            Utils.numFmtCh(_.currentVideo.fakeLikes ?? 0),
            style: kTextStyle(Colors.white.withOpacity(0.8), fontsize: 12.w),
          )
        ],
      ),
      backgroundColor: COLOR.hexColor("#323343"),
      height: 44.w,
      borderRadius: BorderRadius.circular(4.w),
      onTap: () {
        _.likeAction();
      },
    ));
  }

  //分享按钮
  _buildShareBtn() {
    return Expanded(
        child: EasyButton.child(
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(AppImagePath.player_share, width: 18.w, height: 18.w),
          5.w.horizontalSpace,
          Text(
            '分享',
            style: kTextStyle(Colors.white.withOpacity(0.8), fontsize: 12.w),
          )
        ],
      ),
      backgroundColor: COLOR.hexColor("#323343"),
      height: 44.w,
      borderRadius: BorderRadius.circular(4.w),
      onTap: () {
        Get.toShare();
      },
    ));
  }

  ///2个按钮
  Widget _buildBottomBtns(VideoPlayController _) {
    return SizedBox(
      width: double.infinity,
      height: 44.w,
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              children: [
                _buildLikeBtn(_),
                15.w.horizontalSpace,
                _buildShareBtn(),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Image.asset(
              AppImagePath.player_free,
              width: 46.w,
              height: 14.w,
            ),
          ),
        ],
      ),
    );
  }

  _buildGuessLikeCell(VideoBaseModel model, VideoPlayController _) {
    return Column(
      children: [
        Container(
          width: (1.sw - 32.w) / 2.0,
          height: 92.w,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.w)),
          child: ImageView(src: model.hCover),
        ),
        5.w.verticalSpace,
        SizedBox(
          width: (1.sw - 32.w) / 2.0,
          child: Text(
            model.title ?? '',
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: kTextStyle(Colors.white, fontsize: 13.w),
          ),
        )
      ],
    ).onTap(() {
      _.fetchVideoDetailById(model.videoId ?? 0);
    });
  }

  ///播放次数 + 切换线路
  Widget _buildChangeLines(VideoPlayController _) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${Utils.numFmtCh(_.currentVideo.fakeWatchNum ?? 0)}次播放',
          style: kTextStyle(Colors.white.withOpacity(0.6), fontsize: 12.w),
        ),
        if (_.lines.isNotEmpty && _.currentVideo.cdnRes != null)
          DropdownSearch<Tuple2<String, CdnRsp?>>(
            selectedItem: Tuple2(
                _.currentVideo.cdnRes?.line ?? '', _.currentVideo.cdnRes),
            compareFn: (item1, item2) => item1.item1 == item2.item1,
            onChanged: (value) {
              ///
              if (value == null) return;
              if (value.item2 == null) return;
              final id = value.item2?.id ?? '';
              if (id == _.currentLindId && id != '') return;
              _.changeLine(value.item2!);
            },
            mode: Mode.custom,
            items: (f, cs) => [..._.lines.map((e) => Tuple2(e.line ?? '', e))],
            popupProps: PopupProps.menu(
              showSelectedItems: true,
              menuProps: const MenuProps(align: MenuAlign.bottomCenter),
              fit: FlexFit.loose,
              itemBuilder: (context, item, isDisabled, isSelected) {
                return Container(
                  height: 24.w,
                  width: 84.w,
                  color: isSelected
                      ? COLOR.playerThemColor
                      : const Color.fromRGBO(0, 49, 71, 1),
                  alignment: Alignment.center,
                  child: Text(
                    item.item1,
                    style: kTextStyle(
                        isSelected ? Colors.white : COLOR.playerThemColor,
                        fontsize: 10.w),
                  ),
                );
              },
            ),
            dropdownBuilder: (ctx, selectedItem) => SizedBox(
              width: 84.w,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(AppImagePath.player_line,
                      width: 16.w, height: 16.w),
                  5.w.horizontalSpace,
                  Text(
                    selectedItem?.item2?.line ?? '切换线路',
                    style: kTextStyle(Colors.white.withOpacity(0.6),
                        fontsize: 12.w),
                  )
                ],
              ),
            ),
          ),
      ],
    );
  }

  ///底部所有东西
  _buildBottom(VideoPlayController _) {
    final tags = _.currentVideo.tags ?? [];
    final hasTags = tags.isNotEmpty;

    return Expanded(
      child: SizedBox(
        width: double.infinity,
        child: CustomScrollView(
          slivers: [
            5.w.verticalSpace.sliverBox,

            ///下载体验广告
            const DownloadAd().sliverBox,
            10.w.verticalSpace.sliverBox,

            ///标题
            Text(
              _.currentVideo.title ?? '',
              style: kTextStyle(Colors.white,
                  fontsize: 15.w, weight: FontWeight.w500),
            ).sliverBox,
            10.w.verticalSpace.sliverBox,
            if (hasTags)
              Wrap(
                spacing: 10.w,
                runSpacing: 5.w,
                children: tags
                    .map((e) => Text(
                          "#${e.tagsTitle}",
                          style:
                              kTextStyle(COLOR.playerThemColor, fontsize: 12.w),
                        ).onTap(() {
                          Get.toTagVideos(e, short: false);
                        }))
                    .toList(),
              ).sliverBox,
            if (hasTags) 10.w.verticalSpace.sliverBox,
            //播放次数 + 切换线路
            _buildChangeLines(_).sliverBox,
            10.w.verticalSpace.sliverBox,
            //底部2个按钮
            _buildBottomBtns(_).sliverBox,
            12.w.verticalSpace.sliverBox,
            //广告
            const CommonAd().sliverBox,
            15.w.verticalSpace.sliverBox,
            Text(
              '站长推荐',
              style: kTextStyle(Colors.white,
                  fontsize: 16.w, weight: FontWeight.w600),
            ).sliverBox,
            10.w.verticalSpace.sliverBox,

            HeightedGridView.sliver(
              crossAxisCount: 2,
              itemCount: _.guessLikeItems.length,
              itemBuilder: (ctx, i) {
                final model = _.guessLikeItems[i];
                return _buildGuessLikeCell(model, _);
              },
              rowMainAxisAlignment: MainAxisAlignment.start,
              columnSpacing: 8.w,
              rowSepratorBuilder: (context, index) => SizedBox(height: 8.w),
              noData: false,
            ),
          ],
        ).paddingHorizontal(12.w),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _ = Get.find<VideoPlayController>();
    return VisibilityDetector(
      key: const Key('video-player'),
      onVisibilityChanged: _visibleAction,
      child: SafeArea(
        bottom: false,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: GetBuilder<VideoPlayController>(
            init: _,
            dispose: (state) {
              logger.d('VideoPlayController dispose called');
              final player = state.controller?.player;
              player?.pause();
            },
            builder: (__) {
              if (_.player == null) return const AvPlayerLoading();
              return Center(
                child: Column(
                  children: [
                    _buildPlayerView(_, context),
                    _buildBottom(_),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  ///web下全屏后自动播放
  void _autoplayAction(VideoPlayController _, BuildContext context) {
    Timer.periodic(
      const Duration(milliseconds: 1000),
      (timer) {
        _.player?.play();
        timer.cancel();
      },
    );
  }
}
