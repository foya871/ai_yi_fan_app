/*
 * @Author: wangdazhuang
 * @Date: 2025-02-22 13:58:01
 * @LastEditTime: 2025-02-26 20:05:04
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/forbidden/forbidden_page.dart
 */
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../assets/styles.dart';
import '../../generate/app_image_path.dart';
import '../../services/app_service.dart';
import '../../services/user_service.dart';
import '../shi_pin/common/shi_pin_tab/shi_pin_tab_factory.dart';

class ForbiddenPage extends StatelessWidget {
  const ForbiddenPage({super.key});

  Widget _buildContent() {
    final classify = Get.find<AppService>().forbiddenClassify;
    if (classify == null) return const SizedBox.shrink();
    return ShiPinTabFactory.create(
      classify.classifyId,
      classify.type,
    );
  }

  Widget _buildMask() => Container(
        child: Image.asset(
          AppImagePath.shi_pin_forbidden_mask,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.fitWidth,
        ),
      ).onTap(Get.toVip);

  Widget _buildBody() => Stack(
        children: [
          _buildContent(),
          Obx(
            () => Get.find<UserService>().isForbiddenVip
                ? const SizedBox.shrink()
                : _buildMask(),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Scaffold(
          // appBar: AppBar(
          //   centerTitle: true,
          //   automaticallyImplyLeading: false,
          //   titleSpacing: 0,
          //   toolbarHeight: kToolbarHeight,
          //   title: SizedBox(
          //     height: 1.w,
          //   ),
          // ),
          body: _buildBody(),
        ),
      );
}
