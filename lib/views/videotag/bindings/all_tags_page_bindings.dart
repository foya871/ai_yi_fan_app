import 'package:get/get.dart';

import '../controllers/all_tags_page_controller.dart';

class AllTagsPageBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AllTagsPageController());
  }
}
