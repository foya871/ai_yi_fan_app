/*
 * @Author: ziqi jhzq12345678
 * @Date: 2024-08-16 16:33:01
 * @LastEditors: wdz
 * @LastEditTime: 2025-06-19 10:00:33
 * @FilePath: /ai_yi_fan_app/lib/services/storage_service.dart
 */
import 'dart:async';

import 'package:ai_yi_fan_app/model/advertisements/ad_resp_model.dart';
import 'package:ai_yi_fan_app/model/user/user_info_model.dart';
import 'package:ai_yi_fan_app/utils/consts.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../utils/m3u8_download/m3u8_download_record.dart';

enum StorageKey {
  deviceInfo('deviceInfo'),
  //上次成功的域名
  lastSuccessDomain('last_success_domain'),
  deviceId('deviceId'),
  token('token'),
  imageDomain('imageDomain'),
  //搜索记录
  history('history'),

  //我的页面 是否第一次
  isMineFirst('isMineFirst'),

  //应用锁开关
  isAppLock('isAppLock'),

  //设置图标开关
  isChangeAppIcon('isChangeAppIcon'),

  //密码锁
  lockPassword('lockPassword'),

  //注册密码
  registPassword('registPassword'),

  //资源搜索记录
  resourceSearchHistory('resourceSearchHistory'),

  ///在线客服
  oneLineAddress('oneLineAddress'),

  //广告
  advertisement('advertisement'),
  //用户信息
  userInfo('userInfo'),
  m3u8RecordNextId('m3u8RecordNextId'),
  m3u8ResouceMap('m3u8ResouceMap'),
  ;

  const StorageKey(this.name);

  final String name;

  @override
  String toString() => name;
}

class StorageService extends GetxService {
  late final Box _box;
  late final Box<M3u8DownloadRecord> _m3u8Box;

  Future<bool> deleteBox(String boxName) async {
    try {
      await Hive.deleteBoxFromDisk(boxName);
      return true; // 删除成功
    } catch (e) {
      return false; // 删除失败
    }
  }

  Future<bool> clearLocal() async {
    try {
      await Hive.deleteFromDisk();
      return true; // 删除成功
    } catch (e) {
      return false; // 删除失败
    }
  }

  /// 初始化 StorageService 工具类, 并返回类实例
  Future<StorageService> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(
      Consts.generalBoxName,
      encryptionCipher: HiveAesCipher(Consts.generalBoxKey),
    );

    Hive.registerAdapter(M3u8DownloadRecordAdapter());
    _m3u8Box = await Hive.openBox<M3u8DownloadRecord>(
      Consts.m3u8DownloaderBoxName,
      encryptionCipher: HiveAesCipher(Consts.generalBoxKey),
    );

    return this;
  }

  T? _read<T>(StorageKey key) => _box.get(key.name);

  Future<void> _write<T>(StorageKey key, T value) => _box.put(key.name, value);

  Future<void> _delete(StorageKey key) => _box.delete(key.name);

  // deviceId
  String? get deviceId => _read(StorageKey.deviceId);

  Future<void> setDeviceId(String v) => _write(StorageKey.deviceId, v);

// 在线客服
  String? get onlineAPI => _read(StorageKey.oneLineAddress);
  Future<void> setOneLineApI(String v) => _write(StorageKey.oneLineAddress, v);

  // token
  String? get token => _read(StorageKey.token);

  Future<void> setToken(String v) => _write(StorageKey.token, v);

  Future<void> deleteToken() => _delete(StorageKey.token);

// 图片域名
  String? get imgDomain => _read(StorageKey.imageDomain);

  Future<void> setDomain(String v) => _write(StorageKey.imageDomain, v);

  Future<void> deleteImageDomain() => _delete(StorageKey.imageDomain);

  ///ad
  dynamic get advertisement => _read(StorageKey.advertisement);

  Future<void> saveAds(AdRspModel v) async {
    await _write(StorageKey.advertisement, v.toJson());
  }

  dynamic get userInfo => _read(StorageKey.userInfo);

  //文件映射表
  Map<String, String>? get m3u8ResourceMap =>
      _read(StorageKey.m3u8ResouceMap) == null
          ? null
          : Map<String, String>.from(_read(StorageKey.m3u8ResouceMap));

  Future<void> saveM3U8Resource(
      {required String filename, required String realPath}) async {
    final map = m3u8ResourceMap;
    if (map == null) {
      await _write(StorageKey.m3u8ResouceMap, {filename: realPath});
      return;
    }
    map[filename] = realPath;
    await _write(StorageKey.m3u8ResouceMap, map);
  }

  Future<void> saveUserInfo(UserInfo v) async {
    final domain = v.imgDomain ?? '';
    final token = v.token ?? '';
    //保存图片域名
    if (domain.isNotEmpty) {
      setDomain(v.imgDomain ?? '');
    }
    //保存token
    if (token.isNotEmpty) {
      setToken(token);
    }

    await _write(StorageKey.userInfo, v.toJson());
  }

  //history
  List<String> get history => _read(StorageKey.history) ?? [];

  Future<void> setHistory(String v) async {
    if (!history.contains(v)) {
      history.insert(0, v);
    }
    await _write(StorageKey.history, history);
  }

  Future<void> deleteHistory() => _delete(StorageKey.history);

  //域名列表domains
  String get getLastSuccessDomain => _read(StorageKey.lastSuccessDomain) ?? "";

  Future<void> setLastSuccessDomain(String v) =>
      _write(StorageKey.lastSuccessDomain, v);

  /// 资源搜索记录
  List<String> get resourceSearchHistory =>
      _read(StorageKey.resourceSearchHistory) ?? [];

  /// 资源搜索记录
  Future<void> setResourceSearchHistory(String v) async {
    if (!resourceSearchHistory.contains(v)) {
      resourceSearchHistory.insert(0, v);
    }
    await _write(StorageKey.resourceSearchHistory, resourceSearchHistory);
  }

  /// 资源搜索记录
  Future<void> deleteResourceSearchHistory() =>
      _delete(StorageKey.resourceSearchHistory);

  ///我的页面是否第一次的字段
  bool get isMineFirst => _read(StorageKey.isMineFirst) ?? false;

  Future<void> saveMineFirst(bool v) async {
    await _write(StorageKey.isMineFirst, v);
  }

  ///应用锁的字段
  bool get isAppLock => _read(StorageKey.isAppLock) ?? false;

  Future<void> saveMineAppLock(bool v) async {
    await _write(StorageKey.isAppLock, v);
  }

  ///设置桌面图标的字段
  bool get isChangeAppIcon => _read(StorageKey.isChangeAppIcon) ?? false;

  Future<void> saveChangeAppIcon(bool v) async {
    await _write(StorageKey.isChangeAppIcon, v);
  }

  ///设置密码
  String get lockPassword => _read(StorageKey.lockPassword) ?? '';

  Future<void> savelockPassword(String v) async {
    await _write(StorageKey.lockPassword, v);
  }

  ///注册密码
  String get registerPassword => _read(StorageKey.registPassword) ?? '';

  Future<void> saveRegisterPassword(String v) async {
    await _write(StorageKey.registPassword, v);
  }

// deviceInfo
  String? get deviceInfo => _read(StorageKey.deviceInfo);

  Future<void> updateDeviceInfo(String v) => _write(StorageKey.deviceInfo, v);

// =============m3u8Box Start==========

  // 加载所有的下载
  Iterable<M3u8DownloadRecord> get allM3u8DownloadRecords => _m3u8Box.values;

  M3u8DownloadRecord? getM3u8DownloadRecord(int videoId) =>
      _m3u8Box.get(videoId);

  Future<void> saveM3u8DownloadRecord(M3u8DownloadRecord record) =>
      _m3u8Box.put(record.videoId, record);

  Future<void> deleteM3u8DownloadRecord(int videoId) =>
      _m3u8Box.delete(videoId);
}
