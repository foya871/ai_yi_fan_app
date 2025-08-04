/*
 * @Author: wangdazhuang
 * @Date: 2024-10-16 21:26:27
 * @LastEditTime: 2024-10-16 22:37:23
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/src/views/mine/buy/controllers/short_video_list_vc.dart
 */

import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/base_refresh/base_refresh_controller.dart';
import 'package:ai_yi_fan_app/services/user_service.dart';
import '../../../../components/base_refresh/base_refresh_page_counter.dart';
import '../../../../http/api/api.dart';
import '../../../../model/video_base_model.dart';

class ShortVideoListVc extends BaseRefreshController
    with BaseRefreshPageCounter {
  final bool? isbuy;
  ShortVideoListVc({this.isbuy});
  final _pageSize = 30;
  List<VideoBaseModel> videos = List<VideoBaseModel>.of([]);

  @override
  void onInit() {
    onRefresh();
    super.onInit();
  }

  @override
  Future<IndicatorResult> onRefresh() async {
    final userId = Get.find<UserService>().user.userId!;
    resetPage();
    final resp = await Api.fetchBuyedOrLikeShortVideoList(
        page: page, pageSize: _pageSize, userId: userId, isBuy: isbuy ?? false);
    if (resp == null) {
      return IndicatorResult.fail;
    }
    incPage();
    _setList(resp);
    return IndicatorResult.success;
  }

  @override
  Future<IndicatorResult> onLoad() async {
    final userId = Get.find<UserService>().user.userId!;
    final resp = await Api.fetchBuyedOrLikeShortVideoList(
        page: page, pageSize: _pageSize, userId: userId, isBuy: isbuy ?? false);
    if (resp == null) {
      return IndicatorResult.fail;
    }

    _addList(resp);
    if (resp.length < _pageSize) {
      return IndicatorResult.noMore;
    }

    incPage();
    return IndicatorResult.success;
  }

  void _setList(List<VideoBaseModel>? list) {
    videos.clear();
    _addList(list);
  }

  void _addList(List<VideoBaseModel>? list) {
    if (null != list && list.isNotEmpty) {
      videos.addAll(list);
      update([isbuy == true ? 'buy' : 'like']);
    }
  }
}
