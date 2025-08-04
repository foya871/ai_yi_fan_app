import 'package:get/get.dart';
import 'package:ai_yi_fan_app/views/videotag/controllers/tag_videos_page_controller.dart';

class TagVideosPageBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => TagVideosPageController());
  }
}
