import 'package:ai_yi_fan_app/assets/styles.dart';
import 'package:ai_yi_fan_app/components/easy_button.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/app_utils.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:tuple/tuple.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../components/image_view.dart';
import '../../utils/utils.dart';
import 'mine_page_controller.dart';

class MinePage extends GetView<MinePageController> {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: COLOR.color_1A1B29,
      body: _bodyView(),
    );
  }

  _bodyView() {
    return Column(
      children: [
        SizedBox(
          child: VisibilityDetector(
            key: const ValueKey("mine_page"),
            onVisibilityChanged: (info) {
              if (info.visibleFraction == 1.0) {
                controller.userService.updateAll();
              }
            },
            child: Container(
              height: 1.w,
              color: COLOR.color_333333,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                ///头部信息
                AppBar(
                  backgroundColor: COLOR.color_1A1B29,
                  elevation: 0,
                  actions: [
                    IconButton(
                      onPressed: () => controller.onClick("设置"),
                      icon: Image.asset(
                        AppImagePath.mine_mine_setting,
                        width: 21.w,
                        height: 21.w,
                      ),
                    ),
                  ],
                  flexibleSpace: _buildbuildHeadView(),
                ),

                ///功能UI
                Container(
                  color: COLOR.color_1A1B29,
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      10.verticalSpace,
                      _buildFunctionView(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  ///头部信息
  _buildbuildHeadView() {
    return SizedBox(
      height: 240.w,
      child: Stack(
        children: [
          //头部背景
          _buildHeadBgView(),
          // //用户信息
          Positioned(
            top: 80.w,
            left: 0,
            right: 0,
            child: _buildUserInfoView(),
          ),

          ///会员信息
          Positioned(
              left: 14.w,
              right: 14.w,
              bottom: 0,
              child: GestureDetector(
                onTap: () => controller.onClick("VIP"),
                child: Container(
                  height: 70.w,
                  decoration: BoxDecoration(
                      image: const DecorationImage(
                        image: AssetImage(AppImagePath.mine_mine_vip_bg),
                        fit: BoxFit.fill,
                      ),
                      border: Border.all(
                        color: COLOR.white,
                        width: 1.w,
                      )),
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Obx(
                    () => Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // ImageView(
                        //   src: AppImagePath.mine_mine_vip_logo,
                        //   width: 58.w,
                        //   height: 43.8.w,
                        // ),

                        Container(
                            margin: EdgeInsets.only(left: 68.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ImageView(
                                  src: AppImagePath.mine_vip_center_bg,
                                  width: 63.w,
                                  height: 22.w,
                                  fit: BoxFit.fitWidth,
                                ),
                                TextView(
                                  text: controller.userService.isVIP
                                      ? '到期时间：${Utils.dateFmt(controller.userService.user.expiredVip!, [
                                              "yyyy",
                                              "/",
                                              "mm",
                                              "/",
                                              "dd"
                                            ])}'
                                      : '开通会员，畅看海量视频',
                                  fontSize: 12.w,
                                  color: COLOR.color_F3C5A7,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            )),
                        ImageView(
                          src: controller.userService.isVIP
                              ? AppImagePath.mine_vip_vip_buy
                              : AppImagePath.mine_vip_vip_tiyan,
                          width: 86.w,
                          height: 32.w,
                          fit: BoxFit.cover,
                        ),
                        // AppBgView(
                        //   width: 76.w,
                        //   height: 32.w,
                        //   decoration: BoxDecoration(
                        //     color: COLOR.color_FABC8A,
                        //     borderRadius: BorderRadius.circular(15.w),
                        //   ),
                        //   text: controller.userService.isVIP ? "立即续费" : "立即体验",
                        //   textColor: COLOR.color_8d5527,
                        // ),
                      ],
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }

  ///头部背景
  _buildHeadBgView() {
    return Stack(
      children: [
        ImageView(
          src: AppImagePath.mine_mine_top_bg,
          width: double.infinity,
          height: 120.w,
          fit: BoxFit.fill,
        ),
        Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 27.w,
              decoration: BoxDecoration(
                  color: COLOR.color_1A1B29,
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16.w),
                      topRight: Radius.circular(16.w))),
            ))
      ],
    );
  }

  ///用户信息
  _buildUserInfoView() {
    return Container(
      padding: EdgeInsets.only(left: 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Obx(
                () => Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(32.w)),
                    border: Border.all(color: COLOR.white, width: 1.5.w),
                  ),
                  child: ImageView(
                    src: "${controller.userService.user.logo}",
                    width: 64.w,
                    height: 64.w,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(43.w),
                    defaultPlace: AppImagePath.icon_avatar,
                  ).onTap(() {
                    final account = controller.userService.user.account ?? '';
                    if (account.isEmpty) {
                      Get.toNamed(Routes.loginregist);
                      return;
                    }
                    Get.toNamed(Routes.edituserinfo);
                  }),
                ),
              ),
              10.horizontalSpace,
              Obx(() => TextView(
                    text: controller.userService.user.nickName ?? '游客0000',
                    fontSize: 18.w,
                    color: COLOR.white,
                    maxLines: 1,
                    fontWeight: FontWeight.w500,
                    overflow: TextOverflow.ellipsis,
                  )),
              Obx(() {
                final isVip = controller.userService.isVIP ||
                    controller.userService.isForbiddenVip;
                if (isVip) {
                  return ImageView(
                    src: controller.userService.isForbiddenVip
                        ? AppImagePath.mine_vip_card_id_area
                        : AppUtils.getVipTypeToImagePath(
                            controller.userService.user.vipStatus ?? 0),
                    height: 17.w,
                    fit: BoxFit.fitHeight,
                  ).marginLeft(5.w);
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
          5.verticalSpace,
        ],
      ),
    );
  }

  ///我的  相关的
  _buildFunctionView() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: 14.w),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, crossAxisSpacing: 9),
      itemCount: controller.myFunctions.length,
      itemBuilder: (BuildContext context, int index) {
        Tuple2 tuple = controller.myFunctions[index];
        return _buildFunctionItemView(tuple, Size(28.w, 28.w), 12.w);
      },
    );
  }

  _buildFunctionItemView(Tuple2 tuple, Size size, double textSize) {
    return GestureDetector(
      onTap: () => controller.onClick(tuple.item2),
      child: Container(
        width: 76.w,
        height: 70.w,
        // decoration: BoxDecoration(
        //   image: DecorationImage(
        //     image: AssetImage(tuple.item1),
        //   ),
        // ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    tuple.item1,
                    width: 76.w,
                    height: 70.w,
                  ),
                ],
              ),
            ),
            if (tuple.item2 == '我的消息')
              Positioned(
                right: 0,
                top: 0,
                child: Obx(() {
                  final num = controller.userService.user.noticeNotReadNum ?? 0;
                  if (num == 0) return const SizedBox.shrink();
                  return EasyButton.child(
                    Text(
                      '$num',
                      style: kTextStyle(Colors.white, fontsize: 10.w),
                    ),
                    width: 16.w,
                    height: 16.w,
                    borderRadius: BorderRadius.circular(8.w),
                    backgroundColor: COLOR.color_FF4E4E,
                    // padding: EdgeInsets.symmetric(horizontal: 2.w),
                  );
                }),
              ),
          ],
        ),
      ),
    );
  }
}
