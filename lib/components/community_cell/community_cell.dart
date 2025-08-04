import 'package:ai_yi_fan_app/views/player/views/media_kit_custom_controls.dart'
    as custom;
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../generate/app_image_path.dart';
import '../../http/api/api.dart';
import '../../model/community/community_model.dart';
import '../../routes/routes.dart';
import '../../utils/ad_jump.dart';
import '../../utils/app_utils.dart';
import '../../utils/color.dart';
import '../../utils/extension.dart';
import '../../utils/utils.dart';
import '../../views/player/play_center_dispatch.dart';
import '../../views/player/views/av_player_loading.dart';
import '../../views/player/views/comment_list.dart';
import '../diolog/loading/loading_view.dart';
import '../image_view.dart';
import '../rich_text_view.dart';
import '../safe_state.dart';
import '../text_view.dart';

class CommunityCell extends StatefulWidget {
  final CommunityModel model;
  final bool isDetail;
  final int? index; // 测试用
  final Function(List<String> images, int index)? imageOnTap; //评论点击事件

  const CommunityCell(
      {super.key,
      required this.model,
      this.imageOnTap,
      this.isDetail = false,
      this.index});

  @override
  createState() => _CommunityCellState();
}

class _CommunityCellState extends SafeState<CommunityCell> {
  var isLike = false;
  var likeNumber = 0;

  final spacing = 4.w;

  @override
  void initState() {
    super.initState();
    isLike = widget.model.isLike ?? false;
    likeNumber = widget.model.fakeLikes ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: 15.w,
          right: 15.w,
          bottom: 15.w,
          top: widget.isDetail ? 0 : 15.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ///用户的信息 详情
          _buildUserInfoView(),
          8.verticalSpace,

          ///标题内容
          RichTextView(
            text: widget.model.coteries != null &&
                    widget.model.coteries!.isNotEmpty &&
                    widget.model.coteries!.first.name != null &&
                    widget.model.coteries!.first.name!.isNotEmpty
                ? "/${widget.model.coteries?.first.name}/${widget.model.content}"
                : "${widget.model.content}",
            style: TextStyle(color: COLOR.color_A1A1A1, fontSize: 14.w),
            highlightStyle:
                TextStyle(color: COLOR.color_1DACEC, fontSize: 14.w),
            specifyTexts: [
              widget.model.coteries != null &&
                      widget.model.coteries!.isNotEmpty &&
                      widget.model.coteries!.first.name != null &&
                      widget.model.coteries!.first.name!.isNotEmpty
                  ? "/${widget.model.coteries?.first.name}/"
                  : ""
            ],
            onTap: (value) {
              if (value == "/${widget.model.coteries?.first.name}/") {
                ///需要切换tab
              } else {
                jumpExternalAddress(value, null);
              }
            },
          ),
          10.verticalSpace,

          ///图片、或者视频
          widget.model.dynamicType == 2 ? _buildVideoView() : _buildImageView(),
          13.verticalSpace,

          ///操作
          _buildOperateView(),
        ],
      ).onOpaqueTap(() => Get.toCommunityDetail(
            dynamicId: widget.model.dynamicId ?? 0,
            dynamicModel: widget.model,
          )),
    );
  }

  _buildUserInfoView() {
    return Row(
      children: [
        ImageView(
          src: widget.model.logo ?? "",
          width: 44.w,
          height: 44.w,
          defaultPlace: AppImagePath.icon_avatar,
          borderRadius: BorderRadius.circular(22.w),
        ).onOpaqueTap(() => Get.toUserHome(userId: widget.model.userId ?? 0)),
        10.horizontalSpace,
        Expanded(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextView(
                  text: '${widget.model.nickName?.trim()}',
                  color: COLOR.white,
                  fontSize: 16.w,
                  fontWeight: FontWeight.w600,
                ),
                6.horizontalSpace,
                (widget.model.vipType ?? 0) > 0 &&
                        AppUtils.getVipTypeToImagePath(
                                widget.model.vipType ?? 0)
                            .isNotEmpty
                    ? ImageView(
                        src: AppUtils.getVipTypeToImagePath(
                            widget.model.vipType ?? 0),
                        height: 15.w,
                        fit: BoxFit.fitHeight,
                      )
                    : const SizedBox.shrink(),
              ],
            ),
            TextView(
              text: Utils.dateAgo(widget.model.createdAt ?? ""),
              color: COLOR.white,
              fontSize: 12.w,
            ),
          ],
        )),
      ],
    );
  }

  _buildVideoRenderView(PlayCenterDispatch dispatcher) {
    final themColor = COLOR.playerThemColor;
    final videoH = 180.w;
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
        hideBack: true,
        viewSize: Size(Get.width, videoH),
        texturePos: Rect.fromLTWH(0, 0, Get.width, videoH),
      ),
    );

    return Video(
      key: Key(dispatcher.playPath),
      filterQuality: FilterQuality.none,
      controller: dispatcher.playerVC!,
      controls: (__) => controls,
    );
  }

  _buildVideoView() {
    final dispatcher = Get.find<PlayCenterDispatch>();
    return VisibilityDetector(
      key: Key('${widget.model.dynamicId ?? 0}'),
      child: Container(
        height: 180.w,
        color: COLOR.color_959595,
        alignment: Alignment.center,
        child: ListenableBuilder(
          listenable: dispatcher,
          builder: (context, child) {
            final playPath = widget.model.video?.playPath ?? '';
            final isme = dispatcher.playPath.isNotEmpty &&
                dispatcher.playPath == playPath;
            return SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  //封面
                  ImageView(
                    src: widget.model.video?.coverImg?.first ?? "",
                    width: Get.width,
                    height: 180.w,
                  ),

                  ///播放按钮
                  Image.asset(
                    AppImagePath.short_short_play_btn,
                    width: 44.w,
                    height: 44.w,
                  ).onTap(() {
                    final playPath = widget.model.video?.playPath ?? '';
                    if (playPath.isEmpty) return;
                    dispatcher.changePlayerSource(playPath);
                  }),
                  Visibility(
                    visible: isme,
                    child: Positioned.fill(
                      child: dispatcher.playerInitialized
                          ? _buildVideoRenderView(dispatcher)
                          : const AvPlayerLoading(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ).onTap(() {
        Get.toCommunityDetail(
          dynamicId: widget.model.dynamicId ?? 0,
          dynamicModel: widget.model,
        );
      }),
      onVisibilityChanged: (info) {
        if (info.visibleFraction < 1.0) {
          dispatcher.resetPlayer();
        }
      },
    );
  }

  void onImageTap(List<String> images, int index) {
    if (widget.imageOnTap != null) {
      widget.imageOnTap?.call(images, index);
    } else {
      Get.toCommunityDetail(
        dynamicId: widget.model.dynamicId ?? 0,
        dynamicModel: widget.model,
      );
    }
  }

  Widget _buildLengh1(List<String> images) {
    return SizedBox(
      width: double.infinity,
      height: 180.w,
      child: ImageView(
        src: images.first,
        width: double.infinity,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.circular(6.w),
      ).onOpaqueTap(() => onImageTap(images, 0)),
    );
  }

  Widget _buildLengh23(List<String> images) {
    return GridView.count(
      crossAxisCount: images.length,
      childAspectRatio: 1,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      children: images
          .mapIndexed((index, e) => ImageView(
                src: e,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6.w),
              ).onOpaqueTap(() => onImageTap(images, index)))
          .toList(),
    );
  }

  Widget _buildLengh4(List<String> images) {
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 1,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      children: images
          .mapIndexed((index, e) => ImageView(
                src: e,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6.w),
              ).onOpaqueTap(() => onImageTap(images, index)))
          .toList(),
    );
  }

  _buildImageView() {
    List<String> images = widget.model.dynamicImg ?? [];

    if (images.isEmpty) {
      return const SizedBox.shrink();
    }

    if (images.length == 1) {
      return _buildLengh1(images);
    }

    if (images.length == 2 || images.length == 3) {
      return _buildLengh23(images);
    }

    if (images.length == 4) {
      return _buildLengh4(images);
    }

    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: 1,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      children: images
          .mapIndexed((index, e) => ImageView(
                src: e,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.circular(6.w),
              ).onOpaqueTap(() => onImageTap(images, index)))
          .toList(),
    );
  }

  _buildOperateView() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildOperateitemView(
                isLike
                    ? AppImagePath.community_like_s
                    : AppImagePath.community_like,
                Utils.numFmt(likeNumber))
            .onOpaqueTap(
          () => likeOrCanelLike(),
        ),
        _buildOperateitemView(
                AppImagePath.community_chat, "${widget.model.commentNum ?? 0}")
            .onOpaqueTap(() => widget.isDetail ? () {} : showCommentDialog()),
        _buildOperateitemView(AppImagePath.community_share, "分享")
            .onOpaqueTap(() => Get.toShare()),
      ],
    );
  }

  Widget _buildOperateitemView(String imagePath, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ImageView(
          src: imagePath,
          width: 18.w,
          height: 18.w,
          fit: BoxFit.fill,
        ),
        3.horizontalSpace,
        TextView(
          text: title,
          color: COLOR.white,
          fontSize: 12.w,
        ),
      ],
    );
  }

  ///点赞或者取消点赞
  likeOrCanelLike() {
    LoadingView.singleton.wrap(
        context: context,
        asyncFunction: () async {
          Api.likeOrCancelLike(
                  isLike: !isLike, dynamicId: widget.model.dynamicId ?? 0)
              .then((response) {
            if (response) {
              getDynamicDetails();
              // if(likeNumber.value<1000){
              //   getDynamicDetails();
              // }else{
              //   likeNumber.value =
              //       isLike.value ? likeNumber.value - 1 : likeNumber.value + 1;
              //   isLike.value = !isLike.value;
              // }
            }
          });
        });
  }

  getDynamicDetails() {
    Api.getCommunityDynamicDetails(dynamicId: widget.model.dynamicId ?? 0)
        .then((response) {
      if (response != null) {
        setState(() {
          isLike = response.isLike ?? false;
          likeNumber = response.fakeLikes ?? 0;
        });
      }
    });
  }

  showCommentDialog() {
    Get.bottomSheet(
      Container(
        height: MediaQuery.of(context).size.height * 2 / 3,
        color: COLOR.color_161616,
        child: Column(
          children: [
            10.verticalSpace,
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                32.horizontalSpace,
                Expanded(
                  child: Center(
                    child: TextView(
                      text: "全部评论(${widget.model.commentNum ?? 0})",
                      color: COLOR.white,
                      fontSize: 18.w,
                    ),
                  ),
                ),
                Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 18.w,
                ).onOpaqueTap(() {
                  Get.back();
                }),
                14.horizontalSpace,
              ],
            ),
            Expanded(
              child: PlayCommentList(
                dynamicId: widget.model.dynamicId,
                type: CommentTypeEnumValue.circle,
              ),
            ),
          ],
        ),
      ),
      isDismissible: true,
      isScrollControlled: true,
    );
  }
}
