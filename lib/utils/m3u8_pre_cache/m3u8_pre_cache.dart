import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:ai_yi_fan_app/services/storage_service.dart';
// import 'package:ai_yi_fan_app/utils/m3u8_download/m3u8_utils.dart';

// typedef donwloadProgress = void Function(int count, int total);

const _autkeyHeader = '&auth_key=';
const _cacheMaxTsCount = 1;

// const _m3u8Start = '#EXTM3U';
// const _m3u8Version = '#EXT-X-VERSION';
// const _m3u8targetDura = '#EXT-X-TARGETDURATION';
// const _m3u8MediaSqu = '#EXT-X-MEDIA-SEQUENCE';
const _m3u8KeyHeader = '#EXT-X-KEY:METHOD=AES-128,URI=';
// const _m3u8TsDuration = '#EXTINF:';
// const _m3u8End = '#EXT-X-ENDLIST';

abstract class M3u8PreCache {
  static Future<bool?> fileExists(String filePath) async {
    try {
      final file = File(filePath);
      return file.exists();
    } catch (e) {
      return null;
    }
  }

  ///m3u8 ts key都有效
  static String fileName(String url) {
    var ex = p.basename(url);
    if (ex.contains(_autkeyHeader)) {
      ex = ex.split(_autkeyHeader).first;
      return ex;
    }
    return ex;
  }

  static Future<String> cacheRootPath() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    final home = "${documents.path}/m3u8/";
    return home;
  }

  static Future<bool> ensureFile(String dirPath) async {
    try {
      final file = File(dirPath);
      if (!await file.exists()) {
        await file.create();
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<String> _fileSavePath(String url) async {
    final path = await cacheRootPath() + fileName(url);
    return path;
  }

  static Future<String?> _fileFullPath(String m3u8URL) async {
    final path = await _fileSavePath(m3u8URL);
    if (await fileExists(path) == false) return null;
    return path;
  }

  static Future<bool> downloadFile({required String url}) async {
    final savePath = await _fileSavePath(url);
    await ensureFile(savePath);
    Get.find<StorageService>()
        .saveM3U8Resource(filename: fileName(url), realPath: url);
    final options = BaseOptions(responseType: ResponseType.bytes);
    final resp = await Dio(options).download(url, savePath);
    if (resp.statusCode == 200) return true;
    return false;
  }

  ///解析m3u8
  static Future<bool> tryParseM3u8(String m3u8LocalPath) async {
    final file = File(m3u8LocalPath);
    final List<String> lines = await file.readAsLines();
    List<String> modifyLines = [];
    List<String> tsList = List<String>.from([]);
    for (var i = 0; i < lines.length; i++) {
      final element = lines[i];
      if (element.startsWith(_m3u8KeyHeader)) {
        ///key
        var realKey = element.split(_m3u8KeyHeader).last.replaceAll('"', '');
        if (realKey.contains("https")) {
          ///
          final keyPath = await _fileFullPath(realKey);
          if (keyPath != null) {
            ///存在 直接替换
            final newKey = element.replaceAll(realKey, "enc.key");
            modifyLines.add(newKey);
          } else {
            ///本地不存在 download
            final success = await downloadFile(url: realKey);
            if (success) {
              ///
              final newKey = element.replaceAll(realKey, "enc.key");
              modifyLines.add(newKey);
            }
          }
        }
      } else if (element.startsWith("https")) {
        /// ts
        if (tsList.length < _cacheMaxTsCount) {
          final success = await downloadFile(url: element);
          tsList.add(element);
          if (success) {
            ///
            final newTs = element.replaceAll(element, fileName(element));
            modifyLines.add(newTs);
          }
        } else {
          ///添加
          modifyLines.add(element);
        }
      } else {
        ///其他情况
        modifyLines.add(element);
      }
    }
    StringBuffer sb = StringBuffer();
    for (String line in modifyLines) {
      sb.writeln(line);
    }
    await File(m3u8LocalPath).writeAsString(sb.toString());
    return true;
  }

  ///预缓存
  static Future<bool> preCache(String m3u8URL, {bool? parse = false}) async {
    assert(m3u8URL.isNotEmpty, 'm3u8URL can not be empty URL!');
    final m3u8Path = await _fileSavePath(m3u8URL);
    if (await fileExists(m3u8Path) == false) {
      ///下载
      final success = await downloadFile(url: m3u8URL);
      if (success) {
        //下载成功了
        ///解析m3u8
        final fullPath = await _fileFullPath(m3u8URL);
        final result = await tryParseM3u8(fullPath!);
        return result;
      }
      //下载失败
      return false;
    }

    return true;
  }
}
