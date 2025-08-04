import 'dart:async';

import 'package:expandable_richtext/expandable_rich_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';

import '../../../../assets/styles.dart';
import '../../../../components/image_view.dart';
import '../../../../generate/app_image_path.dart';
import '../../../../model/advertisements/ad_resp_model.dart';
import '../../../../model/play/video_detail_model.dart';
import '../../../../services/app_service.dart';
import '../../../../utils/ad_jump.dart';
import '../../../../utils/color.dart';
import '../../../../utils/enum.dart';
import '../../../../utils/extension.dart';
import '../../../../utils/initAdvertisementInfo.dart';

///
/// 左边文字区域
///
class ShortVPDescArea extends StatefulWidget {
  final VideoDetail detail;
  final VoidCallback? onTapBuy;

  const ShortVPDescArea(this.detail, {super.key, this.onTapBuy});

  @override
  State<StatefulWidget> createState() => _State();
}

class _State extends State<ShortVPDescArea> {
  VideoDetail get detail => widget.detail;
  var showFixedAd = true;
  var showMarkAd = true;
  AdvertisementInfos? fixedAd;
  Timer? markTimer;
  int markAdCount = 0;
  AdvertisementInfos? markAd;

  // Widget _buildAd(AdvertisementInfos ad) {
  //   return Obx(() {
  //     if (Get.find<AppService>().shortShowAd) {
  //       return Container(
  //         decoration: BoxDecoration(
  //           color: COLOR.black.withOpacity(0.5),
  //           borderRadius: Styles.borderRadius.all(4.w),
  //         ),
  //         padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 1.w),
  //         alignment: Alignment.center,
  //         child: Text(
  //           ad.adName ?? '',
  //           style: TextStyle(fontSize: 13.w, fontWeight: FontWeight.w500),
  //         ),
  //       );
  //     }
  //     return const SizedBox.shrink();
  //   });
  // }

  @override
  void initState() {
    markAd = initWeightAdvertisementInfo(AdPlaceNameEnum.PLAY_MARK);
    fixedAd = initWeightAdvertisementInfo(AdPlaceNameEnum.SV_BOTTOM_BANNER_APP);
    if (markAd != null) {
      markAdCount = markAd?.minStaySecond ?? 10;
      markTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (markAdCount > 0) {
          markAdCount--;
          if (mounted) {
            setState(() {});
          }
        } else {
          if (mounted) {
            setState(() {
              showMarkAd = false;
            });
          }
          timer.cancel();
        }
      });
    }
    super.initState();
  }

  Widget _buildMarkAd(AdvertisementInfos ad) {
    if (!showMarkAd) return const SizedBox.shrink();

    final adW = 150.w;
    final adH = 30.w;
    final closeH = 18.w;
    final containerW = adW + closeH / 2.0;
    final containerH = adH + closeH / 2.0;
    return SizedBox(
      width: containerW,
      height: containerH,
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          ImageView(
            src: ad.adImage ?? '',
            width: adW,
            height: adH,
          ).onTap(() => kAdjump(ad, ad.adId ?? 0)),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              height: closeH,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(closeH / 2.0),
              ),
              child: Text(
                "$markAdCount",
                style: kTextStyle(Colors.white, fontsize: 10.w),
              ).paddingHorizontal(4.w),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildFixedAd(AdvertisementInfos ad) {
    if (!showFixedAd) return const SizedBox.shrink();
    return SizedBox(
      width: 89.w,
      height: 89.w,
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          ImageView(
            src: ad.adImage ?? '',
            width: 80.w,
            height: 80.w,
          ).onTap(() => kAdjump(ad, ad.adId ?? 0)),
          Positioned(
            right: 0,
            top: 0,
            child: Image.asset(AppImagePath.icons_ic_cancel,
                    width: 18.w, height: 18.w)
                .onTap(() {
              if (mounted) {
                setState(() {
                  showFixedAd = false;
                });
              }
            }),
          )
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return ExpandableRichText(
      detail.title ?? '',
      style: TextStyle(
        fontSize: 14.w,
        fontWeight: FontWeight.w400,
        color: Colors.white,
      ),
      expandText: '展开',
      collapseText: '收起',
      maxLines: 2,
      toggleTextStyle: const TextStyle(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTags() {
    if (detail.tags?.isNotEmpty != true) {
      return const SizedBox.shrink();
    }
    return Wrap(
      spacing: 10.w,
      children: detail.tags!
          .map((e) => Text(
                '#${e.tagsTitle}',
                style: TextStyle(
                  fontSize: 13.w,
                  fontWeight: FontWeight.w500,
                ),
              ).onTap(() => Get.toTagVideos(e, short: true)))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // final ad =
    //     initSequenceAdvertisementInfo(AdPlaceNameEnum.SV_BOTTOM_BANNER_APP)
    //         .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // if (ad != null) ...[
        //   _buildAd(ad),
        //   10.verticalSpaceFromWidth,
        // ],
        if (fixedAd != null) ...[
          _buildFixedAd(fixedAd!),
          10.verticalSpaceFromWidth,
        ],
        if (markAd != null) ...[
          10.verticalSpaceFromWidth,
          _buildMarkAd(markAd!),
          10.verticalSpaceFromWidth,
        ],
        _buildTitle(),
        if (detail.tags?.isNotEmpty == true) ...[
          10.verticalSpaceFromWidth,
          _buildTags(),
        ]
      ],
    );
  }
}
