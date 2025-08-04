import 'package:get/get.dart';
import 'package:ai_yi_fan_app/model/community/community_classify_model.dart';
import 'package:ai_yi_fan_app/views/community/classify_tabs/community_tui_jian_tab_controller.dart';

import '../../http/api/api.dart';

class CommunityPageController extends GetxController with StateMixin<void> {
  final classifyList = <CommunityClassifyModel>[];

  ///获取分类
  Future<void> getCategoryData() async {
    change(null, status: RxStatus.loading());
    final response = await Api.getCommunityClassificationLists(isAll: false);
    if (response.isEmpty) {
      change(null, status: RxStatus.error());
      return; // ??
    } else {
      classifyList.assignAll([CommunityClassifyModel.all(), ...response]);
      _bindTab();
      change(null, status: RxStatus.success());
    }
  }

  void _bindTab() {
    for (final e in classifyList) {
      Get.lazyPut(() => CommunityTuiJianTabController(e), tag: '${e.id}');
    }
  }

  @override
  void onInit() {
    getCategoryData();
    super.onInit();
  }
}
