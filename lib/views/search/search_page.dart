import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/app_bg_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:ai_yi_fan_app/views/search/search_view.dart';

import 'search_page_controller.dart';

class SearchPage extends GetView<SearchPageController> {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBarView(),
      body: _buildbodyView(),
    );
  }

  _buildAppBarView() {
    return AppBar(
      titleSpacing: 0,
      title: SearchView(
          editingController: controller.searchTextController,
          onSearch: () {
            controller.startToSearch(controller.searchTextController.text, 1);
          }),
    );
  }

  _buildbodyView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TextView(text: "历史搜索", color: COLOR.white, fontSize: 16.w),
              const Spacer(),
              ImageView(
                      src: AppImagePath.search_ic_clear,
                      width: 16.w,
                      height: 16.w)
                  .onOpaqueTap(
                () => controller.clearHistory(),
              ),
            ],
          ),
          10.verticalSpace,
          _buildSearchHistory(),
          20.verticalSpace,
          TextView(text: "热门搜索", color: COLOR.white, fontSize: 16.w),
          10.verticalSpace,
          _buildSearchHotWord(),
        ],
      ),
    ).paddingSymmetric(horizontal: 14.w, vertical: 10.w);
  }

  _buildSearchHistory() {
    return Obx(
      () => Wrap(
        spacing: 8.w,
        runSpacing: 10.w,
        alignment: WrapAlignment.start,
        children: controller.history
            .map((e) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppBgView(
                      height: 30.w,
                      radius: 15.w,
                      backgroundColor: COLOR.color_2D2D2D,
                      padding: EdgeInsets.symmetric(horizontal: 15.w),
                      text: e,
                      textColor: COLOR.white,
                      textSize: 14.w,
                    )
                  ],
                ).onOpaqueTap(() {
                  controller.startToSearch(e, 1);
                }))
            .toList(),
      ),
    );
  }

  _buildSearchHotWord() {
    return Obx(() => GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 7.w,
          ),
          itemCount: controller.tags.length,
          itemBuilder: (context, index) {
            return TextView(
              text: "${index + 1}.  ${controller.tags[index].hotTitle}",
              color: COLOR.white,
              fontSize: 12.w,
            ).onOpaqueTap(() {
              controller.startToSearch(controller.tags[index].hotTitle ?? "",
                  controller.tags[index].videoMark ?? 0);
            });
          },
        ));
  }
}
