/*
 * @Author: wangdazhuang
 * @Date: 2025-03-07 14:57:19
 * @LastEditTime: 2025-03-14 18:55:27
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/components/restart_app/restart_app_dialog.dart
 */
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/http/service/special_code_pop.dart';
import 'package:ai_yi_fan_app/services/storage_service.dart';
import 'package:restart_app/restart_app.dart';
import 'package:universal_html/html.dart';

abstract class RestartAppDialog {
  static void show({String? msg}) {
    SmartDialog.showLoading(
      animationBuilder: (controller, child, animationParam) {
        return SpecialCodePop(
          title: msg,
          desc: "请点击确定重新初始化app",
          tap: () async {
            final localStore = Get.find<StorageService>();
            if (kIsWeb) {
              localStore.clearLocal();
            } else {
              await localStore.clearLocal();
            }
            SmartDialog.dismiss();
            final origin = window.location.origin;
            Restart.restartApp(webOrigin: kIsWeb ? origin : null);
          },
        );
      },
      alignment: Alignment.center,
    );
  }
}
