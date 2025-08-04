import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../components/base_refresh/base_refresh_share_tab_widget.dart';
import '../../../components/community_cell/community_cell.dart';
import '../../../components/grid_view/heighted_grid_view.dart';
import '../../../components/tab_bar_indicator/easy_fixed_indicator.dart';
import '../../../model/community/community_classify_model.dart';
import '../../../model/community/community_model.dart';
import '../../../utils/ad_utils.dart';
import '../../../utils/color.dart';
import '../../../utils/enum.dart';
import '../../../utils/extension.dart';
import '../ad/ad_top_grid_view.dart';
import '../ad/ad_view.dart';
import 'community_tui_jian_tab_controller.dart';

class CommunityTuiJianTab extends StatefulWidget {
  final CommunityClassifyModel classify;

  const CommunityTuiJianTab(this.classify, {super.key});

  @override
  State<CommunityTuiJianTab> createState() => _CommunityTuiJianTabState();
}

class _CommunityTuiJianTabState extends State<CommunityTuiJianTab> {
  // 用TabBar 或者 Row或者其他的 都行
  // 这里用TabBar只是方便调整样式
  Widget _buildTabBar(CommunityTuiJianTabController _) => TabBar(
        controller: _.tabController,
        tabs: CommunityTuiJianTabController.tabs
            .map((e) => Tab(text: e.item1))
            .toList(),
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelStyle: TextStyle(
          fontSize: 17.w,
          fontWeight: FontWeight.w600,
          color: COLOR.white,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 17.w,
          fontWeight: FontWeight.w600,
          color: COLOR.color_A1A1A1,
        ),
        indicator: EasyFixedIndicator(
          color: COLOR.themColor,
          width: 20.w,
          height: 3.w,
        ),
        dividerHeight: 0,
      );

  Widget _buildDynamics(CommunityTuiJianTabController _) => Obx(() {
        final data = _.getCurrentData<CommunityModel>();
        final dataInited = _.currentDataInited;
        return HeightedGridView.sliver(
          crossAxisCount: 1,
          itemCount: data.length,
          itemBuilder: (ctx, index) => _buildItemView(data[index], index),
          rowSepratorBuilder: (context, index) =>
              Container(height: 4.w, color: COLOR.hexColor("1c1c23")),
          noData: dataInited,
        );
      });

  Widget _buildBody(CommunityTuiJianTabController _) => CustomScrollView(
        slivers: [
          const AdTopGridView().sliver,
          _buildTabBar(_).sliver,
          _buildDynamics(_),
        ],
      );

  int interval = 0;
  int intervalText = 0;

  @override
  void initState() {
    super.initState();
    interval = AdUtils.interval(AdPlaceNameEnum.HORIZONTAL_INSERT);
    intervalText = AdUtils.interval(AdPlaceNameEnum.COMMUNITY_WORD_INSERT);
  }

  @override
  Widget build(BuildContext context) {
    final _ =
        Get.find<CommunityTuiJianTabController>(tag: '${widget.classify.id}');

    return BaseRefreshShareTabWidget(_, child: _buildBody(_));
  }

  _buildItemView(CommunityModel model, int index) {
    // 判断是否需要插入广告或广告文本
    bool adInterval = false;
    if (interval > 0)adInterval =  (index + 1) % interval == 0;

    bool adTextInterval = false;
    if (intervalText > 0)adTextInterval =  (index + 1) % intervalText == 0;

    // 如果同时满足插入广告和广告文本的条件，交替插入
    if (adInterval && adTextInterval) {
      // 根据index的奇偶性交替插入
      if ((index ~/ interval) % 2 == 0) {
        adTextInterval = false;
      } else {
        adInterval = false;
      }
    }

    // 构建列表项
    return Column(
      children: [
        CommunityCell(model: model),
        if (adInterval || adTextInterval) ...[
          Container(height: 5.w, color: COLOR.white.withOpacity(0.3)),
          SizedBox(height: 6.w),
          if (adInterval) buildAdViewCommunity(),
          if (adTextInterval) buildAdTextViewCommunity(),
          SizedBox(height: 6.w),
        ],
      ],
    );
  }
}
