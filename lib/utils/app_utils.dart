/*
 * @Author: wangdazhuang
 * @Date: 2025-02-22 09:02:42
 * @LastEditTime: 2025-02-27 13:32:19
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/utils/app_utils.dart
 */
import 'package:flutter/services.dart';
import 'package:ai_yi_fan_app/components/diolog/dialog.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';

import '../components/easy_toast.dart';
import 'logger.dart';

abstract class AppUtils {
  ///复制到粘贴板
  static Future<bool> copyToClipboard(String content) async {
    try {
      if (content.isNotEmpty) {
        await Clipboard.setData(ClipboardData(text: content));
        showToast("复制成功");
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  ///获取粘贴板的内容
  static Future<String> paste() async {
    var clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    return clipboardData?.text ?? '';
  }

  ///用户VIP身份：0：普通用户 2：周卡 3：月卡 4：季卡 5：年卡 6：永久卡 7:禁区月卡 8:禁区年卡
  static String getVipTypeToImagePath(int vipType) {
    String imagePath = '';
    if (vipType == 2) {
      imagePath = AppImagePath.mine_vip_card_id_week;
    } else if (vipType == 3) {
      imagePath = AppImagePath.mine_vip_card_id_month;
    } else if (vipType == 4) {
      imagePath = AppImagePath.mine_vip_card_id_season;
    } else if (vipType == 5) {
      imagePath = AppImagePath.mine_vip_card_id_year;
    } else if (vipType == 6) {
      imagePath = AppImagePath.mine_vip_card_id_year;
    } else if (vipType == 7 || vipType == 8) {
      imagePath = AppImagePath.mine_vip_card_id_area;
    }
    return imagePath;
  }

//复制内容
  static Future<void> copy(String? text, {bool allowEmpty = false}) async {
    if (allowEmpty) {
      text ??= '';
    } else {
      if (text == null || text.isEmpty) {
        return;
      }
    }
    try {
      await Clipboard.setData(ClipboardData(text: text));
      EasyToast.show('复制成功');
    } catch (e) {
      logger.d('copy fail $text');
    }
  }
}
