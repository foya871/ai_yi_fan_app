import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:ai_yi_fan_app/components/no_more/no_data.dart';
import 'package:ai_yi_fan_app/components/short_widget/video_base_cell.dart';
import 'package:ai_yi_fan_app/components/tab_bar_indicator/easy_fixed_indicator.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';
import 'package:ai_yi_fan_app/utils/color.dart';

import 'search_result_page_controller.dart';
import 'search_view.dart';

class SearchResultPage extends GetView<SearchResultPageController> {
  const SearchResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: controller.tabController,
              children: [
                _buildVideoList(isLongVideo: true),
                _buildVideoList(isLongVideo: false)
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      titleSpacing: 0,
      title: SearchView(
        editingController: controller.searchTextController,
        onSearch: controller.getSearchResult,
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: controller.tabController,
      tabs: controller.tabs,
      isScrollable: true,
      labelStyle: TextStyle(
          fontSize: 17.w, fontWeight: FontWeight.w600, color: COLOR.white),
      unselectedLabelStyle: TextStyle(
          fontSize: 17.w,
          fontWeight: FontWeight.w600,
          color: COLOR.color_A1A1A1),
      indicator: EasyFixedIndicator(
          color: COLOR.themColor, width: 20.w, height: 3.w),
      dividerHeight: 0,
    );
  }

  Widget _buildVideoList({required bool isLongVideo}) {
    return EasyRefresh(
      controller: isLongVideo
          ? controller.refreshControllerLong
          : controller.refreshControllerShort,
      refreshOnStart: true,
      onRefresh: () => controller.getSearchResult(isRefresh: true),
      onLoad: () => controller.getSearchResult(isRefresh: false),
      child: PagedGridView<int, VideoBaseModel>(
        padding: EdgeInsets.only(top: 10, left: 14.w, right: 14.w),
        addAutomaticKeepAlives: true,
        pagingController: isLongVideo
            ? controller.pagingControllerLong
            : controller.pagingControllerShort,
        builderDelegate: PagedChildBuilderDelegate<VideoBaseModel>(
          firstPageProgressIndicatorBuilder: (_) => const SizedBox.shrink(),
          newPageProgressIndicatorBuilder: (_) => const SizedBox.shrink(),
          noItemsFoundIndicatorBuilder: (_) => const NoData(),
          itemBuilder: (_, item, __) => isLongVideo
              ? VideoBaseCell.small(video: item)
              : VideoBaseCell.big(video: item),
        ),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          mainAxisSpacing: 10.w,
          crossAxisSpacing: 8.w,
          crossAxisCount: 2,
          childAspectRatio: isLongVideo ? 163 / 150 : 163 / 270,
        ),
      ),
    );
  }
}
