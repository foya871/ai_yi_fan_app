import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';

import '../../../assets/styles.dart';
import '../../../components/base_refresh/base_refresh_simple_widget.dart';
import '../../../components/no_more/no_data_warp.dart';
import '../../../model/tag/tags_model.dart';
import '../../../utils/color.dart';
import '../../../utils/extension.dart';
import '../controllers/all_tags_page_controller.dart';

class AllTagsPage extends GetView<AllTagsPageController> {
  const AllTagsPage({super.key});

  Widget _buildOne(TagsModel model) => Container(
        decoration: BoxDecoration(
          color: COLOR.white.withOpacity(0.2),
          borderRadius: Styles.borderRadius.all(15.w),
        ),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 6.w),
        child: Text(
          model.tagsTitle,
          style: TextStyle(fontSize: 13.w),
        ),
      ).onOpaqueTap(
        () => Get.toTagVideos(model, classify: controller.classify),
      );

  Widget _buildBody() => CustomScrollView(
        slivers: [
          Obx(
            () {
              final data = controller.data;
              final dataInited = controller.dataInited;
              return NoDataWarp(
                noData: dataInited,
                spacing: 12.w,
                runSpacing: 24.w,
                children: data
                    .map((e) => _buildOne(e))
                    // .map((e) => Text('111'))
                    .toList(),
              ).sliver;
            },
          )
        ],
      ).baseMarginHorizontal;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('全部标签')),
        body: BaseRefreshSimpleWidget(
          controller,
          enableLoad: false, // 一次拉完
          child: _buildBody(),
        ),
      );
}
