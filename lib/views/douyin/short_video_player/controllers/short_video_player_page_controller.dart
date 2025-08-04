import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:ai_yi_fan_app/env/environment_service.dart';
import 'package:ai_yi_fan_app/utils/m3u8_pre_cache/m3u8_cache_local_server.dart';

import '../../../../http/api/api.dart';
import '../../../../model/play/cdn_model.dart';
import '../../../../model/video_base_model.dart';
import '../../../../services/app_service.dart';
import '../../../../utils/consts.dart';
import '../../../../utils/enum.dart';
import '../../../../utils/logger.dart';
import '../../../../utils/m3u8_pre_cache/m3u8_pre_cache.dart';
import '../../../../utils/utils.dart';
import '../common/short_v_p_cell_controller.dart';
import '../common/short_video_model.dart';

enum ShortVideoPlayerMode { local, recommend }

const _pageSize = 60;
const _invisibleItemsThreshold = 5; // 提前加载下一页的数量
const _preLoadDetailCount = 3; // 详情预加载数量

class ShortVideoPlayerPageController extends GetxController with StateMixin {
  ShortVideoPlayerMode? mode;
  ShortVideoPlayerPageController({this.mode = ShortVideoPlayerMode.local});

  final pagingController = PagingController<int, ShortVideoModel>(
    firstPageKey: Consts.pageFirst,
    invisibleItemsThreshold: _invisibleItemsThreshold,
  );
  late final PageController? pageController;
  final webUnmuteTouched = false.obs;
  int currentIndex = -1;
  bool pageVisible = false;
  final cellControllers = <int, ShortVPCellController>{};

  void preLoadDetail(int index) {
    final itemList = pagingController.itemList;
    if (itemList == null || itemList.isEmpty) return;
    if (index < 0) return;
    final length = itemList.length;
    int preCount = 0;
    while (index < length) {
      final item = itemList[index++];
      item.fetchDetail();
      preCount++;
      if (preCount >= _preLoadDetailCount) {
        break;
      }
    }
  }

  void onVisibleChange(bool pageVisible) {
    this.pageVisible = pageVisible;
    // 这里分为两种情况,
    // 1. 当本页面还在加载中就切走了，cell还未创建
    // 2. 当cell 已经加载完成了再切走
    // 所以 这里不直接使用 findCellController
    cellControllers[currentIndex]?.onPageVisibleChange(pageVisible);
  }

  void onPageIndexChanged(int index) {
    logger.d('onPageIndexChanged $index');
    deleteCellController(currentIndex);
    currentIndex = index;
    preLoadDetail(currentIndex);
    cellControllers[currentIndex]?.onPageIndexChange(currentIndex);
    if (Environment.enableM3u8PreCache) _preCache(index);
  }

  void _cache(int index) {
    final model = pagingController.itemList![index].base;
    if (model.authKey != null && model.cdnRes != null) {
      M3u8PreCache.preCache(model.playerPath);
    }
  }

  void _preCache(int index) {
    final pre = index - 1;
    final next = index + 1;
    if (pre >= 0) {
      _cache(pre);
    }
    if (next < pagingController.itemList!.length) {
      _cache(next);
    }
  }

  ShortVPCellController findCellController(int index) {
    return cellControllers.putIfAbsent(
      index,
      () => Get.find<ShortVPCellController>(tag: mode!.index.toString()),
    );
  }

  void deleteCellController(int index) {
    final c = cellControllers[index];
    if (c == null) return;
    Get.asap(() {
      c.onDelete();
      Get.log('"ShortVPCellController index:$index" onClose() called');
      Get.log('"ShortVPCellController index:$index" deleted from memory');
      cellControllers.remove(index);
    });
  }

  void _fetchLocalVideos(int page,
      {required List<VideoBaseModel> videos, required int idx}) {
    List<ShortVideoModel> items = [];
    int index = 0;
    items.addAll(
      videos.map((e) => ShortVideoModel(e, index: index++)),
    );
    if (page == Consts.pageFirst) {
      preLoadDetail(0);
    }
    if (videos.isNotEmpty) {
      currentIndex = idx;
    }
    pagingController.appendLastPage(items);
  }

  Future<void> _fetchRemoteVideos(int page) async {
    List<VideoBaseModel>? resp;

    final classify = Get.find<AppService>()
        .shiPinTabs
        .firstWhereOrNull((e) => e.type == ShiPinClassifyTypeEnum.short);
    if (classify != null) {
      resp = await Api.fetchVideosByClassify(
        classifyId: classify.classifyId,
        page: page,
        pageSize: _pageSize,
        sortType: VideoSortTypeEnum.latest,
      );
    }
    if (resp == null) {
      pagingController.error = 'error';
      return;
    }

    List<ShortVideoModel> items = [];
    final currentLength = pagingController.itemList?.length ?? 0;
    int index = currentLength;

    items = resp.map((e) => ShortVideoModel(e, index: index++)).toList();

    if (page == Consts.pageFirst) {
      if (items.isNotEmpty) {
        currentIndex = 0;
      }
      preLoadDetail(0);
    }
    if (resp.length < _pageSize) {
      pagingController.appendLastPage(items);
    } else {
      pagingController.appendPage(items, page + 1);
    }
  }

  @override
  void onInit() {
    pagingController.addStatusListener((status) {
      if (status == PagingStatus.loadingFirstPage) {
        currentIndex = -1;
        _deleteAllCellController();
      }
    });

    final localVideos =
        Utils.asType<List<VideoBaseModel>>(Get.arguments?['videos']);
    final localVideoIdx = Utils.asType<int>(Get.arguments?['idx']) ?? 0;

    if (localVideos != null) {
      int idx = localVideoIdx;
      if (idx < 0) {
        idx = 0;
      } else if (idx >= localVideos.length) {
        idx = localVideos.length - 1;
      }
      if (localVideos.isEmpty) {
        pageController = null;
      } else {
        pageController = PageController(initialPage: idx);
      }
      pagingController.addPageRequestListener(
        (page) =>
            _fetchLocalVideos(page, videos: localVideos, idx: localVideoIdx),
      );
    } else {
      pageController = null;
      pagingController.addPageRequestListener(_fetchRemoteVideos);
    }

    super.onInit();
  }

  void _deleteAllCellController() {
    cellControllers.forEach((k, _) => deleteCellController(k));
  }

  @override
  void onClose() {
    _deleteAllCellController();
    pageController?.dispose();
    pagingController.dispose();

    super.onClose();
  }
}
