/*
 * @Author: wangdazhuang
 * @Date: 2024-10-17 19:28:16
 * @LastEditTime: 2024-10-17 19:28:33
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/src/model/mine/spread_user_model.dart
 */
import 'package:json2dart_safe/json2dart.dart';

class SpreadUserModel {
  int? userId;
  String? nickName;
  String? createdAt;

  SpreadUserModel({
    this.userId,
    this.nickName,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('nickName', this.nickName)
      ..put('userId', this.userId)
      ..put('createdAt', this.createdAt);
  }

  SpreadUserModel.fromJson(Map<String, dynamic> json) {
    this.userId = json.asInt('userId');
    this.createdAt = json.asString('createdAt');
    this.nickName = json.asString('nickName');
  }

  static SpreadUserModel toBean(Map<String, dynamic> json) =>
      SpreadUserModel.fromJson(json);
}
