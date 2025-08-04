import 'package:ai_yi_fan_app/components/app_bg_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/components/save_screen/save_screen.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/utils/app_utils.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../utils/color.dart';
import 'agent_page_controller.dart';

///代理赚钱
class AgentPage extends GetView<AgentPageController> {
  const AgentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBodyView(),
    );
  }

  _buildBodyView() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // ///用户信息
            // 20.verticalSpace, _buildUserInfoView(),

            // ///提现金额
            // 20.verticalSpace, _buildWithdrawAmountView(),

            ///二维码推广
            20.verticalSpace,
            _buildAgentShareView(),

            ///保存和分享
            30.verticalSpace, _buildSaveAndShareView(),

            ///常见问题图片
            20.verticalSpace,
            _buildAgentFaq()

            // 40.verticalSpace,
          ],
        ),
      ),
    );
  }

  ///二维码推广
  _buildAgentShareView() {
    return Container(
      width: 330.w,
      height: 469.w,
      // decoration: BoxDecoration(
      //     color: COLOR.hexColor("010101"),
      //     border: Border.all(color: COLOR.hexColor("#ff9000"))),
      alignment: Alignment.bottomCenter,
      child: CarouselSlider.builder(
        options: CarouselOptions(
            autoPlay: false,
            height: 469.w,
            enlargeCenterPage: true,
            enlargeStrategy: CenterPageEnlargeStrategy.zoom,
            // 显示比例
            viewportFraction: 1,
            pageSnapping: true,
            // 启用无限循环
            enableInfiniteScroll: true,
            initialPage: 0,
            onPageChanged: (index, reason) {
              controller.index = index;
            }),
        itemCount: controller.cardTestList.length,
        itemBuilder: (context, index, pageViewIndex) {
          return Screenshot(
            controller: controller.screenshotControllers[index],
            child: AppBgView(
              width: 330.w,
              height: 469.w,
              imagePath: controller.cardTestList[index],
              alignment: Alignment.bottomCenter,
              padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 0.w),
              // radius: 6.w,
              child: index == 2
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 110.w,
                          height: 110.w,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.w)),
                          padding: EdgeInsets.all(5.w),
                          child: Obx(() => QrImageView(
                                padding: EdgeInsets.all(1.w),
                                data: controller.url.value,
                                size: 100.w,
                                backgroundColor: Colors.white,
                              )),
                        ),
                        40.verticalSpace,
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 110.w,
                          height: 110.w,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6.w)),
                          padding: EdgeInsets.all(5.w),
                          child: Obx(() => QrImageView(
                                padding: EdgeInsets.all(1.w),
                                data: controller.url.value,
                                size: 100.w,
                                backgroundColor: Colors.white,
                              )),
                        ),
                        4.horizontalSpace,
                        Container(
                          width: 193.w,
                          height: 110.w,
                          padding: EdgeInsets.all(14.w),
                          decoration: const BoxDecoration(
                              image: DecorationImage(
                                  image: AssetImage(
                                      AppImagePath.mine_agent_code_bg))),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextView(
                                text: "我的推广码：",
                                color: COLOR.hexColor("#d8d8d8"),
                                fontSize: 18.w,
                              ),
                              Obx(
                                () => TextView(
                                  text: controller.inviteCode.value,
                                  color: COLOR.white,
                                  fontSize: 24.w,
                                  fontWeight: FontWeight.w600,
                                  maxLines: 1,
                                ),
                              ),
                              Obx(
                                () => TextView(
                                  text: controller.url.value,
                                  maxLines: 1,
                                  color: COLOR.white.withOpacity(0.8),
                                  fontSize: 14.w,
                                  fontWeight: FontWeight.w400,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              10.horizontalSpace,
                            ],
                          ),
                        )
                      ],
                    ).paddingBottom(16.w),
            ),
          );
        },
      ),
    );
  }

  ///保存和分享
  _buildSaveAndShareView() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          AppImagePath.mine_agent_save_picture,
          height: 40.w,
          width: 150.w,
          fit: BoxFit.fitHeight,
        ).onTap(() {
          SaveScreen.onCaptureClick(
              Get.context!, controller.screenshotControllers[controller.index],
              isBack: false);
        }),
        Image.asset(
          AppImagePath.mine_agent_copy_link,
          height: 40.w,
          width: 150.w,
          fit: BoxFit.fitHeight,
        ).onTap(() {
          AppUtils.copyToClipboard(controller.url.value);
        }),
      ],
    );
  }

  _buildAgentFaq() {
    return Column(
      children: [
        // Row(
        //   mainAxisAlignment: MainAxisAlignment.center,
        //   children: [
        //     Container(
        //       width: 77.w,
        //       height: 1,
        //       decoration: BoxDecoration(
        //           gradient: LinearGradient(colors: [
        //         const Color.fromRGBO(255, 144, 0, 0),
        //         COLOR.hexColor("#ff9000")
        //       ])),
        //     ),
        //     TextView(
        //       text: "分享奖励",
        //       style: kTextStyle(COLOR.hexColor("#ff9000"), fontsize: 18.w),
        //     ).marginHorizontal(12.w),
        //     Container(
        //       width: 77.w,
        //       height: 1,
        //       decoration: BoxDecoration(
        //           gradient: LinearGradient(
        //               begin: Alignment.centerRight,
        //               end: Alignment.centerLeft,
        //               colors: [
        //             const Color.fromRGBO(255, 144, 0, 0),
        //             COLOR.hexColor("#ff9000"),
        //           ])),
        //     ),
        //   ],
        // ),
        ImageView(
          src: AppImagePath.mine_share_jl,
          width: 244.w,
          height: 25.w,
        ),
        ImageView(
          src: AppImagePath.mine_agent_faq_1,
          width: 332.w,
          height: 106.w,
        ).marginOnly(top: 13.w, bottom: 10.w),
        ImageView(
          src: AppImagePath.mine_agent_faq_2,
          width: 332.w,
          height: 145.w,
        )
      ],
    );
  }
}
