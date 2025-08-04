import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/user/user_info_model.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/services/storage_service.dart';
import '../../../../components/easy_toast.dart';
import '../../../../model/image_upload_resp_model.dart';
import '../../../../model/mine/share_link_model.dart';
import '../../../../routes/routes.dart';
import '../../../../services/user_service.dart';
import '../../../../utils/loading_dialog.dart';
import '../../../../utils/logger.dart';

class EditUserInfoController extends GetxController {
  final us = Get.find<UserService>();
  var share = ShareRespModel();

  get userInfo => us.user;
  late final modifyresp;
  bool showAccount = true;
  final node = FocusNode();

  late TextEditingController nickNameController =
      TextEditingController(text: userInfo.nickName);

  Future postUploadImg(Uint8List bytes) async {
    showCustomDialog(Get.context!, "正在上传中,请稍候..");
    try {
      ImageUploadRspModel? resp =
          await httpInstance.uploadImage(bytes, (int count, int total) {
        logger.d("$count/$total");
      });
      if (resp != null) {
        final result = resp!.fileName;
        try {
          modifyresp = await httpInstance.post(url: 'user/modify/info', body: {
            'logo': result,
          });
        } catch (e) {
          if (e is Map) {}
        }
      }
      EasyToast.show('上传成功');
    } catch (_) {
      EasyToast.show('上传失败');
    }
    closeDialog(Get.context!);
  }

  Future<void> postModifyInfo({
    String name = "",
    String persign = "",
    String birthday = "",
    String bodyShape = "",
    String cityCode = "",
    String emotion = "",
    String height = "",
    String intention = "",
    String prefer = "",
    String weight = "",
  }) async {
    showCustomDialog(Get.context!, "提交中,请稍候..");
    try {
      await httpInstance.post(url: 'user/modify/info', body: {
        'nickName': name.isEmpty ? null : name,
        'personSign': persign.isEmpty ? null : persign,
        'birthday': birthday.isEmpty ? null : '$birthday 00:00:00',
        'bodyShape': bodyShape.isEmpty ? null : bodyShape,
        'cityCode': cityCode.isEmpty ? null : cityCode,
        'emotion': cityCode.isEmpty ? null : emotion,
        'height': height.isEmpty ? null : int.parse(height),
        'intention': intention.isEmpty ? null : intention,
        'prefer': prefer.isEmpty ? null : prefer,
        'weight': weight.isEmpty ? null : int.parse(weight),
      });
      EasyToast.show('修改成功');
      Get.back();
    } catch (_) {
      EasyToast.show('修改失败');
    }
    closeDialog(Get.context!);
  }

  Future loginOut() async {
    showCustomDialog(Get.context!, "退出中,请稍候..");
    try {
      await httpInstance.post(url: 'user/account/logout');
      EasyToast.show('已退出登录');
      // refreshPage();
      Get.back();
    } catch (_) {}
    closeDialog(Get.context!);
  }

  Future postSetAccountPwd(String account, String pwd) async {
    showCustomDialog(Get.context!, "设置中,请稍候..");
    try {
      final resp = await httpInstance.post(
          url: 'user/register',
          body: {
            "account": account.trim(),
            "password": pwd.trim(),
          },
          complete: UserInfo.fromJson);
      if (resp is UserInfo) {
        Get.find<StorageService>().setToken(resp.token!);
        EasyToast.show("设置成功");
        Get.back();
      }
    } catch (_) {}
    closeDialog(Get.context!);
  }

  Future<void> postExchangeVip(String reCode) async {
    showCustomDialog(Get.context!, "提交中,请稍候..");
    try {
      if (reCode.isNotEmpty) {
        await httpInstance.post(url: 'user/redeem/vip', body: {
          'reCode': reCode,
        });
      }
      EasyToast.show('兑换成功');
      Get.back();
    } catch (_) {}
    closeDialog(Get.context!);
  }

  Future getUserInfo() async {
    await us.updateAPIUserInfo();
  }

  void setShowAcc() {
    showAccount = false;
  }

  void onClick(String str) {
    switch (str) {
      case '账号':
        Get.toNamed(Routes.loginregist);
        break;

      case "切换账号":
        Get.back();
        Get.toNamed(Routes.loginregist);
        break;

      case "保存":
        postModifyInfo(name: nickNameController.text);
        break;
    }
  }
}
