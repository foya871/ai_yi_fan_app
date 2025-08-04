import 'package:json2dart_safe/json2dart.dart';

class NewAdModel{
  String? id;
  String? name;
  String? icon;
  int? jumpType;
  String? link;

  NewAdModel({this.id,this.name,this.icon,this.jumpType,this.link,});

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('id',this.id)
      ..put('name',this.name)
      ..put('icon',this.icon)
      ..put('jumpType',this.jumpType)
      ..put('link',this.link);
  }

  NewAdModel.fromJson(Map<String, dynamic> json) {
    this.id=json.asString('id');
    this.name=json.asString('name');
    this.icon=json.asString('icon');
    this.jumpType=json.asInt('jumpType');
    this.link=json.asString('link');
  }

  static NewAdModel toBean(Map<String, dynamic> json) => NewAdModel.fromJson(json);
}