import 'dart:io';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/services/storage_service.dart';
import 'package:ai_yi_fan_app/utils/m3u8_pre_cache/m3u8_pre_cache.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf/shelf.dart' as sh;
import 'package:shelf/shelf_io.dart' as io;

abstract class M3u8CacheLocalServer {
  static const _port = 1234;

  static String remoteM3u82Local({required String videoURL}) {
    final m3u8name = M3u8PreCache.fileName(videoURL);
    Get.find<StorageService>()
        .saveM3U8Resource(filename: m3u8name, realPath: videoURL);
    final local = 'http://localhost:$_port/$m3u8name';
    return local;
  }

  static String? local2RemoteURL({required String resource}) {
    final m3u8name = M3u8PreCache.fileName(resource);
    final map = Get.find<StorageService>().m3u8ResourceMap;
    if (map == null) return m3u8name;
    if (!map.containsKey(resource)) return m3u8name;
    return map[resource];
  }

  static bool _isM3u8(String resource) {
    return resource.endsWith(".m3u8");
  }

  // static bool _isKey(String resource) {
  //   return resource.endsWith(".key");
  // }

  // static bool _isTs(String resource) {
  //   return resource.endsWith(".ts");
  // }

  static Future<sh.Response> response(
      {required String fullpath, required String resource}) async {
    if (_isM3u8(resource)) {
      ///m3u8资源
      final content = File(fullpath).readAsStringSync();
      return sh.Response.ok(content);
    }

    ///key + ts
    // if (_isKey(resource) || _isTs(resource)) {
    final content = await File(fullpath).readAsBytes();
    return sh.Response.ok(content);
    // }
  }

  static Future<bool> start() async {
    var router = Router();
    router.get('/<resource>', (sh.Request request, String resource) async {
      final fullpath =
          await M3u8PreCache.cacheRootPath() + M3u8PreCache.fileName(resource);
      final localExsit = await M3u8PreCache.fileExists(fullpath) ?? false;
      //存在 取本地文件缓存
      if (localExsit) return response(fullpath: fullpath, resource: resource);
      //不存在
      final realPath = local2RemoteURL(resource: resource);
      if (realPath == null) return null;
      await M3u8PreCache.downloadFile(url: realPath);
      if (_isM3u8(resource)) {
        ///m3u8没有缓存
        await M3u8PreCache.preCache(realPath);
        M3u8PreCache.tryParseM3u8(fullpath);
      }
      return response(fullpath: fullpath, resource: resource);
    });
    await io.serve(router, 'localhost', _port);
    return true;
  }
}
