import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/model/lives_model.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:screenshot/screenshot.dart';

import '../../generate/app_image_path.dart';
import 'live_page_controller.dart';
import 'tab_child_view.dart';

class LivePage extends GetView<LivePageController> {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: COLOR.black,
      appBar: AppBar(
        backgroundColor: COLOR.black,
        automaticallyImplyLeading: false,
        title: ImageView(
          src: AppImagePath.live_title,
          width: 76.w,
          height: 18.w,
        ),
        flexibleSpace: FlexibleSpaceBar(
          background: ImageView(
            src: AppImagePath.live_title_bg,
            height: 18.w,
          ),
        ),
      ),
      body: _buildBodyView(),
    );
  }

  _buildBodyView() {
    return Column(
      children: [
        _buildTabBar(),
        Expanded(child: _buildTabView()),
      ],
    );
  }

  _buildTabBar() {
    return TabBar(
      tabs: controller.tabs,
      controller: controller.tabController,
      dividerHeight: 0,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      labelColor: COLOR.white,
      unselectedLabelColor: COLOR.color_999999,
    );
  }

  _buildTabView() {
    return TabBarView(
      controller: controller.tabController,
      children: List.generate(controller.tabs.length, (index) {
        return TabChildView(tabIndex: index).keepAlive;
      }),
    );
  }
}
