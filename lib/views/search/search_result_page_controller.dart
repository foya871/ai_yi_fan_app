import 'dart:math';

import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:ai_yi_fan_app/components/diolog/loading/loading_view.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/search_video_model.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';
import 'package:ai_yi_fan_app/services/storage_service.dart';
import 'package:ai_yi_fan_app/utils/logger.dart';

class SearchResultPageController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final service = Get.find<StorageService>();

  TextEditingController searchTextController = TextEditingController();
  List<Tab> tabs = const [Tab(text: "长视频"), Tab(text: "短视频")].obs;

  RxList<String> history = <String>[].obs;
  String keyWord = "";
  int videoType = 1; //1长视频 2短视频
  late TabController tabController;

  final PagingController<int, VideoBaseModel> pagingControllerLong =
      PagingController(firstPageKey: 1);
  final PagingController<int, VideoBaseModel> pagingControllerShort =
      PagingController(firstPageKey: 1);
  final EasyRefreshController refreshControllerLong = EasyRefreshController();
  final EasyRefreshController refreshControllerShort = EasyRefreshController();
  int pageIndexLong = 1;
  int pageIndexShort = 1;

  @override
  void onInit() {
    keyWord = Get.arguments['keyWord'];
    videoType = Get.arguments['videoType'];
    tabController = TabController(
        length: tabs.length, vsync: this, initialIndex: videoType - 1);
    super.onInit();
  }

  @override
  onReady() {
    super.onReady();
    searchTextController.text = keyWord;
    startToSearch(keyWord);
  }

  startToSearch(String key) {
    if (key.isEmpty) {
      return;
    }
    keyWord = key;
    history.value = service.history;
    addHistory(keyWord);
  }

  void addHistory(String v) {
    if (!history.contains(v)) {
      history.insert(0, v);
      service.setHistory(v);
    }
  }

  Future<void> getSearchResult({bool isRefresh = true}) async {
    int index = tabController.index + 1;
    bool isLongVideo = index == 1;

    int currentPage = isLongVideo ? pageIndexLong : pageIndexShort;

    if (isRefresh) {
      currentPage = 1;
    } else {
      currentPage++;
    }

    try {
      final result = await LoadingView.singleton.wrap(
        context: Get.context!,
        asyncFunction: () => httpInstance.get(
          url: '/search/keyWord',
          queryMap: {
            'searchWord': keyWord,
            'videoMark': index,
            'page': currentPage,
            'pageSize': 20
          },
          complete: SearchVideoModel.fromJson,
        ),
      );

      List<VideoBaseModel> videoList = result?.videoList ?? [];

      if (videoList.isNotEmpty) {
        if (isRefresh) {
          (isLongVideo ? pagingControllerLong : pagingControllerShort)
              .refresh();
        }
        (isLongVideo ? pagingControllerLong : pagingControllerShort)
            .appendPage(videoList, currentPage);

        if (isLongVideo) {
          pageIndexLong = currentPage;
        } else {
          pageIndexShort = currentPage;
        }
      } else {
        (isLongVideo ? pagingControllerLong : pagingControllerShort)
            .appendLastPage([]);
      }
    } catch (e) {
      (isLongVideo ? pagingControllerLong : pagingControllerShort)
          .appendLastPage([]);
    }
  }
}
