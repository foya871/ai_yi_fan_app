import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:ai_yi_fan_app/components/base_refresh/base_refresh_widget.dart';
import 'package:ai_yi_fan_app/model/mine/fans_club_model.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:ai_yi_fan_app/views/mine/mine_buy/mine_buy_brushvideo_controller.dart';
import 'package:ai_yi_fan_app/views/mine/mine_buy/mine_buy_comunity_controller.dart';
import 'package:ai_yi_fan_app/views/mine/mine_buy/mine_buy_fans_club_cell.dart';
import 'package:ai_yi_fan_app/views/mine/mine_buy/mine_buy_fansclub_controller.dart';
import 'package:ai_yi_fan_app/views/mine/mine_buy/mine_buy_video_controller.dart';

import '../../../../components/no_more/no_data.dart';
import '../../../../components/short_widget/video_base_cell.dart';
import '../../../model/community/community_date_model.dart';
import '../../douyin/short_video_list_cell.dart';

class MinesBuyPage extends StatelessWidget {
  final title;

  const MinesBuyPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    if (title == "视频") {
      final controller = Get.find<MineBuyVideoController>();
      return BaseRefreshWidget(
        controller,
        child: PagedGridView<int, VideoBaseModel>(
          padding: EdgeInsets.only(top: 10, left: 14.w, right: 14.w),
          addAutomaticKeepAlives: true,
          pagingController: controller.pagingControllers,
          builderDelegate: PagedChildBuilderDelegate<VideoBaseModel>(
            firstPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            newPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            noMoreItemsIndicatorBuilder: (context) => const SizedBox.shrink(),
            noItemsFoundIndicatorBuilder: (context) => const NoData(),
            itemBuilder: (context, item, index) =>
                VideoBaseCell.small(video: item),
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisSpacing: 10.w,
              crossAxisSpacing: 8.w,
              crossAxisCount: 2,
              childAspectRatio: 182 / 134),
        ),
      );
    }
    if (title == "刷片") {
      final controller = Get.find<MineBuyBrushVideoController>();
      return BaseRefreshWidget(
        controller,
        child: PagedGridView<int, VideoBaseModel>(
          padding: EdgeInsets.only(top: 10, left: 14.w, right: 14.w),
          addAutomaticKeepAlives: true,
          pagingController: controller.pagingControllers,
          builderDelegate: PagedChildBuilderDelegate<VideoBaseModel>(
            firstPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            newPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            noMoreItemsIndicatorBuilder: (context) => const SizedBox.shrink(),
            noItemsFoundIndicatorBuilder: (context) => const NoData(),
            itemBuilder: (context, item, index) => ShortVideoListCell(
              model: item,
              width: 182.w,
              titleColor: Colors.white,
            ).onTap(() => Get.toShortVideoPlay(controller.videos, idx: index)),
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              mainAxisSpacing: 10.w,
              crossAxisSpacing: 8.w,
              crossAxisCount: 2,
              childAspectRatio: 182 / 300),
        ),
      );
    }
    if (title == "G圈") {
      final controller = Get.find<MineBuyCommunityController>();
      return BaseRefreshWidget(controller,
          child: PagedListView<int, CommunityDateModel>(
              padding: EdgeInsets.only(top: 10, left: 14.w, right: 14.w),
              addAutomaticKeepAlives: true,
              pagingController: controller.pagingControllers,
              builderDelegate: PagedChildBuilderDelegate<CommunityDateModel>(
                  firstPageProgressIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  newPageProgressIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  noMoreItemsIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  noItemsFoundIndicatorBuilder: (context) => const NoData(),
                  itemBuilder: (context, item, index) => Container())));
    }
    if (title == "粉丝团") {
      final controller = Get.find<MineBuyFansClubController>();
      return BaseRefreshWidget(controller,
          child: PagedListView<int, FansClubModel>(
              padding: EdgeInsets.only(top: 10, left: 14.w, right: 14.w),
              addAutomaticKeepAlives: true,
              pagingController: controller.pagingControllers,
              builderDelegate: PagedChildBuilderDelegate<FansClubModel>(
                  firstPageProgressIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  newPageProgressIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  noMoreItemsIndicatorBuilder: (context) =>
                      const SizedBox.shrink(),
                  noItemsFoundIndicatorBuilder: (context) => const NoData(),
                  itemBuilder: (context, item, index) =>
                      MineBuyFansClubCell(model: item))));
    }
    return Container();
  }
}
