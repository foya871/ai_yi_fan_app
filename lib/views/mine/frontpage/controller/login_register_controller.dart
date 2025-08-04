import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/user/user_info_model.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/utils/save_account_dialog.dart';

import '../../../../components/easy_toast.dart';
import '../../../../http/api/api.dart';
import '../../../../model/mine/share_link_model.dart';
import '../../../../services/storage_service.dart';
import '../../../../services/user_service.dart';
import '../../../../utils/loading_dialog.dart';

class LoginRegisterController extends GetxController {
  final localStore = Get.find<StorageService>();
  final us = Get.find<UserService>();
  var url = ''.obs;

  @override
  void onInit() {
    _getSharedLink();
    super.onInit();
  }

  Future postLogin(String account, String password) async {
    showCustomDialog(Get.context!, "登录中,请稍候..");
    try {
      final u = await httpInstance.post(
          url: 'user/account/login',
          body: {
            'account': account.trim(),
            'password': password.trim(),
          },
          complete: UserInfo.fromJson);
      if (u is UserInfo) {
        EasyToast.show("登录成功");
        localStore.setToken(u.token!);
        localStore.saveUserInfo(u);
      }
      Get.back();
    } catch (_) {}
    closeDialog(Get.context!);
  }

  Future postRegister(String account, String pwd) async {
    showCustomDialog(Get.context!, "注册中,请稍候..");
    try {
      final resp = await httpInstance.post(
          url: 'user/register',
          body: {
            "account": account.trim(),
            "password": pwd.trim(),
          },
          complete: UserInfo.fromJson);
      if (resp is UserInfo) {
        localStore.setToken(resp.token!);
        localStore.saveUserInfo(resp);
        localStore.saveRegisterPassword(pwd.trim());
        EasyToast.show("注册成功");
        Get.back();
      }
    } catch (_) {}
    closeDialog(Get.context!);
  }

  Future _getSharedLink() async {
    try {
      final result = await Api.getShareLink();
      if (result is ShareRespModel) {
        url.value = result.url ?? '';
      }
    } catch (e) {
      return null;
    }
  }

  String getMainDomainFromUrl() {
    Uri uri = Uri.parse(url.value);
    if (url.value.isEmpty) return '';
    return uri.host.split('.').length > 2
        ? '${uri.scheme}://${uri.authority}'
        : '${uri.scheme}://${uri.host}';
  }
}
