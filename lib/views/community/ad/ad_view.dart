/*
 * @Author: wangdazhuang
 * @Date: 2025-02-28 21:31:32
 * @LastEditTime: 2025-03-05 20:46:14
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/community/ad/ad_view.dart
 */
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ai_yi_fan_app/components/app_bg_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/model/advertisements/ad_resp_model.dart';
import 'package:ai_yi_fan_app/utils/ad_jump.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/enum.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:ai_yi_fan_app/utils/initAdvertisementInfo.dart';

buildAdViewCommunity() {
  final ad = initWeightAdvertisementInfo(AdPlaceNameEnum.HORIZONTAL_INSERT);
  if (ad == null) return const SizedBox.shrink();
  return AppBgView(
    width: double.infinity,
    radius: 8.w,
    padding: EdgeInsets.symmetric(horizontal: 8.w),
    child: Stack(
      children: [
        ImageView(
          src: ad.adImage ?? '',
          width: double.infinity,
          fit: BoxFit.fill,
          borderRadius: BorderRadius.circular(8.w),
        ),
        Positioned(
          bottom: 5.w,
          right: 5.w,
          child: AppBgView(
            radius: 3.w,
            backgroundColor: COLOR.black.withOpacity(0.7),
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.w),
            text: '广告',
            textColor: COLOR.white,
            textSize: 10.w,
          ),
        ),
      ],
    ),
  ).onOpaqueTap(() => kAdjump(ad, ad.adId));
}

buildAdTextViewCommunity() {
  final ad =
      initSequenceAdvertisementInfo(AdPlaceNameEnum.COMMUNITY_WORD_INSERT);
  if (ad.isEmpty) return const SizedBox.shrink();
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.symmetric(horizontal: 8.w),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      crossAxisSpacing: 4.w,
      mainAxisSpacing: 4.w,
      childAspectRatio: 3.5,
    ),
    itemCount: ad.length,
    itemBuilder: (context, index) {
      return _buildAdTextItemView(ad[index]);
    },
  );
}

_buildAdTextItemView(AdvertisementInfos ad) {
  return AppBgView(
    backgroundColor: COLOR.color_161616,
    border: Border.all(color: COLOR.randomColor(), width: 1.w),
    height: 18.w,
    text: '${ad.adName}',
    textColor: COLOR.randomColor(),
    onTap: () => kAdjump(ad, ad.adId),
  );
}
