import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:tuple/tuple.dart';

import '../../../components/base_refresh/base_refresh_share_tab_controller.dart';
import '../../../components/base_refresh/base_refresh_tab_key.dart';
import '../../../http/api/api.dart';
import '../../../model/community/community_classify_model.dart';
import '../../../model/community/community_model.dart';

const _pageSize = 60;
const _useObs = true;

class _DataKeeper
    extends BaseRefreshDataKeeperWithScrollOffset<CommunityModel> {
  final String id;
  final int type;

  _DataKeeper({required this.id, required this.type});

  @override
  bool get useObs => _useObs;

  @override
  Future<List<CommunityModel>?> dataFetcher(int page,
          {required bool isRefresh}) =>
      Api.getCommunityDynamicLists(
        id: id,
        type: type,
        page: page,
        pageSize: _pageSize,
      );

  @override
  bool noMoreChecker(List resp) => resp.length < _pageSize;
}

class CommunityTuiJianTabController extends BaseRefreshShareTabController
    with GetSingleTickerProviderStateMixin {
  static const tabs = [
    Tuple2('精选', 1),
    Tuple2('最新', 2),
    Tuple2('最热', 3),
  ];
  late final TabController tabController;
  final CommunityClassifyModel classify;

  CommunityTuiJianTabController(this.classify) : super(enableJump: false);

  @override
  bool get useObs => _useObs;

  @override
  BaseRefreshDataKeeperWithScrollOffset initDataKeeper(
      BaseRefreshTabKey tabKey) {
    final key = tabKey as BaseRefreshTabIndexKey;
    return _DataKeeper(id: classify.id ?? "00000", type: tabs[key.index].item2);
  }

  @override
  void onInit() {
    tabController = TabController(length: tabs.length, vsync: this)
      ..addListener(() {
        if (tabController.indexIsChanging) return;
        onTabChange(BaseRefreshTabIndexKey(tabController.index));
      });
    // 初始化当前
    currentTabKey = BaseRefreshTabIndexKey(tabController.index);
    super.onInit();
  }

  @override
  dispose() {
    tabController.dispose();
    super.dispose();
  }
}
