/*
 * @Author: wangdazhuang
 * @Date: 2025-02-17 11:57:19
 * @LastEditTime: 2025-03-06 10:40:54
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/mine/share/agent/agent_page_controller.dart
 */
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/http/api/api.dart';
import 'package:ai_yi_fan_app/services/user_service.dart';
import 'package:screenshot/screenshot.dart';

import '../../../../routes/routes.dart';

class AgentPageController extends GetxController {
  final userService = Get.find<UserService>();
  List<ScreenshotController> screenshotControllers = [
    ScreenshotController(),
    ScreenshotController(),
    ScreenshotController(),
    ScreenshotController(),
  ];
  List<String> cardTestList = [
    AppImagePath.mine_agent_share_bg_1,
  ];
  int index = 0;
  var inviteCode = ''.obs;
  var url = ''.obs;

  @override
  void onInit() {
    super.onInit();
    inviteCode.value = userService.user.inviteCode ?? "";
    _getSharedLink();
  }

  Future _getSharedLink() async {
    try {
      final result = await Api.getShareLink();
      if (result == null) return;
      url.value = result.url ?? '';
      if (url.value.isEmpty) return '';
    } catch (e) {
      return null;
    }
  }
}
