/*
 * @Author: wangdazhuang
 * @Date: 2025-02-19 16:14:12
 * @LastEditTime: 2025-02-25 15:56:20
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/mine/mine_message/mine_message_page_controller.dart
 */
import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:ai_yi_fan_app/model/message/mine_message_model.dart';

import '../../../../components/base_refresh/base_refresh_page_counter.dart';
import '../../../../http/api/api.dart';

class MineMessagePageController extends GetxController
    with BaseRefreshPageCounter {
  EasyRefreshController refreshController = EasyRefreshController();

  final PagingController<int, MineMessageModel> pagingControllers =
      PagingController(firstPageKey: 1);

  onRefresh() async {
    resetPage();
    return await getMineMessageList(isRefresh: true);
  }

  onLoad() async {
    incPage();
    return await getMineMessageList();
  }

  getMineMessageList({bool isRefresh = false}) async {
    try {
      if (isRefresh) {
        pagingControllers.refresh();
      }
      final response = await Api.getMineMessageList(page: page, pageSize: 20);
      if (response!.isNotEmpty) {
        pagingControllers.appendPage(response, page);
      } else {
        pagingControllers.appendLastPage([]);
      }
    } catch (_) {}
  }
}
