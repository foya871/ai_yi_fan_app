import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';

import '../../../../components/tab_bar_indicator/easy_fixed_indicator.dart';
import '../../../../routes/routes.dart';
import '../../../../utils/color.dart';
import '../../../../utils/extension.dart';
import '../../../shi_pin/common/shi_pin_tab/shi_pin_tab_factory.dart';
import '../../controllers/shi_pin_tab_controller.dart';

class ShiPinTab extends GetView<ShiPinTabController> {
  const ShiPinTab({super.key});

  Widget _buildTabBar() {
    return SizedBox(
      height: 28.w,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TabBar(
              controller: controller.tabController,
              tabs: controller.tabs
                  .map((e) => Tab(text: e.classifyTitle))
                  .toList(),
              tabAlignment: TabAlignment.start,
              labelStyle: TextStyle(
                color: COLOR.white,
                fontSize: 16.w,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                color: COLOR.white.withOpacity(0.6),
                fontSize: 16.w,
              ),
              isScrollable: true,
              dividerHeight: 0,
              labelPadding: EdgeInsets.only(right: 20.w),
              indicator: EasyFixedIndicator(
                width: 26.w,
                height: 3.w,
                color: const Color(0xff1dacec),
              ),
            ),
          ),
          5.w.horizontalSpace,
          Image.asset(
            AppImagePath.ic_search,
            width: 22.w,
            height: 22.w,
          ).onTap(() {
            final classifyId =
                controller.tabs[controller.tabController.index].classifyId;
            Get.toSearchPage(classifyId: classifyId);
          }),
          12.w.horizontalSpace,
        ],
      ),
    );
  }

  Widget _buildTabBarView() {
    final views = controller.tabs
        .map((e) => ShiPinTabFactory.create(e.classifyId, e.type).keepAlive)
        .toList();
    return TabBarView(controller: controller.tabController, children: views);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        centerTitle: false,
        title: _buildTabBar().baseMarginL,
      ),
      body: Column(
        children: [Expanded(child: _buildTabBarView())],
      ),
    );
  }
}
