import 'package:ai_yi_fan_app/views/mine/buy/controllers/buy_video_page_controller.dart';
import 'package:get/get.dart';

class BuyVideoPageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => BuyVideoPageController(),
    );
  }
}
