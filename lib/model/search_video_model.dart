import 'package:json2dart_safe/json2dart.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';

class SearchVideoModel {
  List<VideoBaseModel>? videoList;
  String? domain;

  SearchVideoModel({
    this.videoList,
    this.domain,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('videoList', this.videoList)
      ..put('domain', this.domain);
  }

  SearchVideoModel.fromJson(Map<String, dynamic> json) {
    videoList = json.asList<VideoBaseModel>('videoList', VideoBaseModel.toBean);
    this.domain = json.asString('domain');
  }

  static SearchVideoModel toBean(Map<String, dynamic> json) =>
      SearchVideoModel.fromJson(json);
}
