import 'package:json2dart_safe/json2dart.dart';

import 'station.dart';

class SysPartnerCellModel {
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? name;
  String? icon;
  String? link;
  dynamic innerLink;
  dynamic apkLink;
  int? sortNum;
  bool? isOpen;
  List<Station>? stations;
  int? labelType;
  int? clickNum;
  DateTime? startTime;
  DateTime? stopTime;
  dynamic protocolLink;
  int? type;
  dynamic remove;

  SysPartnerCellModel({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.name,
    this.icon,
    this.link,
    this.innerLink,
    this.apkLink,
    this.sortNum,
    this.isOpen,
    this.stations,
    this.labelType,
    this.clickNum,
    this.startTime,
    this.stopTime,
    this.protocolLink,
    this.type,
    this.remove,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('id', this.id)
      ..put('createdAt', this.createdAt?.toIso8601String())
      ..put('updatedAt', this.updatedAt?.toIso8601String())
      ..put('name', this.name)
      ..put('icon', this.icon)
      ..put('link', this.link)
      ..put('innerLink', this.innerLink)
      ..put('apkLink', this.apkLink)
      ..put('sortNum', this.sortNum)
      ..put('isOpen', this.isOpen)
      ..put('stations', this.stations?.map((e) => e.toJson()).toList())
      ..put('labelType', this.labelType)
      ..put('clickNum', this.clickNum)
      ..put('startTime', this.startTime?.toIso8601String())
      ..put('stopTime', this.stopTime?.toIso8601String())
      ..put('protocolLink', this.protocolLink)
      ..put('type', this.type)
      ..put('remove', this.remove);
  }

  SysPartnerCellModel.fromJson(Map<String, dynamic> json) {
    this.id = json.asString('id');
    this.createdAt = json.asString('createdAt') != null
        ? DateTime.tryParse(json.asString('createdAt')!)
        : null;
    this.updatedAt = json.asString('updatedAt') != null
        ? DateTime.tryParse(json.asString('updatedAt')!)
        : null;
    this.name = json.asString('name');
    this.icon = json.asString('icon');
    this.link = json.asString('link');
    this.innerLink = json['innerLink'];
    this.apkLink = json['apkLink'];
    this.sortNum = json.asInt('sortNum');
    this.isOpen = json.asBool('isOpen');
    this.stations = json.asList<Station>(
        'stations', (v) => Station.fromJson(Map<String, dynamic>.from(v)));
    this.labelType = json.asInt('labelType');
    this.clickNum = json.asInt('clickNum');
    this.startTime = json.asString('startTime') != null
        ? DateTime.tryParse(json.asString('startTime')!)
        : null;
    this.stopTime = json.asString('stopTime') != null
        ? DateTime.tryParse(json.asString('stopTime')!)
        : null;
    this.protocolLink = json['protocolLink'];
    this.type = json.asInt('type');
    this.remove = json['remove'];
  }

  static SysPartnerCellModel toBean(Map<String, dynamic> json) =>
      SysPartnerCellModel.fromJson(json);
}
