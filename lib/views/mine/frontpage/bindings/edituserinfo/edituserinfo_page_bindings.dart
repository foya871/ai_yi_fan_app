import 'package:get/get.dart';
import 'package:ai_yi_fan_app/views/mine/frontpage/controller/edit_userinfo_controller.dart';

class EditUserInfoPageBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditUserInfoController());
  }
}
