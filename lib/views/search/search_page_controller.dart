import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/classify/classify_hot_model.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/services/storage_service.dart';

class SearchPageController extends GetxController {
  final service = Get.find<StorageService>();

  TextEditingController searchTextController = TextEditingController();
  RxList<String> history = <String>[].obs;
  var keyWord = ''.obs;
  RxList<ClassifyHotModel> tags = <ClassifyHotModel>[].obs;
  int classifyId = 1;

  @override
  void onInit() {
    classifyId = Get.arguments['classifyId'];
    super.onInit();
  }

  @override
  onReady() {
    super.onReady();
    history.value = service.history;
    getHotSearch();
  }

  startToSearch(String key, int videoMark) {
    if (key.isEmpty) {
      return;
    }
    keyWord.value = key;
    addHistory(key);
    history.value = service.history;
    Get.toNamed(
      Routes.searchresult,
      arguments: {
        'keyWord': key,
        'videoType': videoMark,
      },
    );
  }

  void addHistory(String v) {
    if (!history.contains(v)) {
      history.insert(0, v);
      service.setHistory(v);
    }
  }

  void clearHistory() {
    history.value = [];
    service.deleteHistory();
  }

  getHotSearch() {
    httpInstance
        .get(
            url: '/search/hot/newList',
            queryMap: {'classifyId': classifyId},
            complete: ClassifyHotModel.fromJson)
        .then((value) {
      if (value != null && value.isNotEmpty) {
        tags.addAll(value);
      }
    });
  }
}
