/*
 * @Author: wangdazhuang
 * @Date: 2025-02-18 21:00:57
 * @LastEditTime: 2025-03-14 16:07:58
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/home/home_controller.dart
 */
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/sys_site_domain_manager_model/sys_site_domain_manager_model.dart';
import 'package:ai_yi_fan_app/sys_station_model/sys_station_model.dart';

class HomePageController extends GetxController
    with GetTickerProviderStateMixin {
  final tabInitIndex = 0.obs;

  final stationList = <SysStationModel>[].obs;

  late TabController tabController;

  final siteDomain = ''.obs;

  final _isFetchStationListIng = false.obs;

  void changeTab(int index) {
    tabInitIndex.value = index;
  }

  @override
  void onInit() {
    final tab = Get.parameters['home_tab_index'] ?? '0';
    tabInitIndex.value = int.parse(tab);
    tabController = TabController(length: stationList.length, vsync: this);

    if (stationList.isEmpty && !_isFetchStationListIng.value) {
      _initStationList();
    }

    if (siteDomain.isEmpty) {
      _initSiteDomain();
    }
    super.onInit();
  }

  _initStationList() async {
    try {
      _isFetchStationListIng.value = true;
      List<SysStationModel>? res = await httpInstance.get(
        url: "sys/station/list",
        queryMap: {
          'type': 1,
        },
        complete: SysStationModel.fromJson,
      );

      if (res != null) {
        stationList.value = res;
        tabController = TabController(length: stationList.length, vsync: this);
      }
    } finally {
      _isFetchStationListIng.value = false;
    }
  }

  _initSiteDomain() async {
    SysSiteDomainManagerModel res =
        await httpInstance.get<SysSiteDomainManagerModel>(
      url: "sys/siteDomain",
      complete: SysSiteDomainManagerModel.fromJson,
    );
    if (res.domain != null) {
      siteDomain.value = res.domain ?? '';
    }
  }
}
