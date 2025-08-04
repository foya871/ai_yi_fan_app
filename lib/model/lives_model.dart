import 'package:json2dart_safe/json2dart.dart';

class LivesModel {
  String? createdAt;
  List<Girls>? girls;
  bool? isLiveStreamVip;
  int? type;
  String? updatedAt;

  LivesModel({
    this.createdAt,
    this.girls,
    this.isLiveStreamVip,
    this.type,
    this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('createdAt', this.createdAt)
      ..put('girls', this.girls?.map((v) => v.toJson()).toList())
      ..put('isLiveStreamVip', this.isLiveStreamVip)
      ..put('type', this.type)
      ..put('updatedAt', this.updatedAt);
  }

  LivesModel.fromJson(Map<String, dynamic> json) {
    this.createdAt = json.asString('createdAt');
    girls = json.asList<Girls>(
        'girls', (v) => Girls.fromJson(Map<String, dynamic>.from(v)));
    this.isLiveStreamVip = json.asBool('isLiveStreamVip');
    this.type = json.asInt('type');
    this.updatedAt = json.asString('updatedAt');
  }

  static LivesModel toBean(Map<String, dynamic> json) =>
      LivesModel.fromJson(json);
}

class Girls {
  String? avatarUrl;
  String? hlsPlaylist;
  String? previewUrlThumbSmall;
  String? status;
  String? username;
  int? viewersCount;

  Girls({
    this.avatarUrl,
    this.hlsPlaylist,
    this.previewUrlThumbSmall,
    this.status,
    this.username,
    this.viewersCount,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('avatarUrl', this.avatarUrl)
      ..put('hlsPlaylist', this.hlsPlaylist)
      ..put('previewUrlThumbSmall', this.previewUrlThumbSmall)
      ..put('status', this.status)
      ..put('username', this.username)
      ..put('viewersCount', this.viewersCount);
  }

  Girls.fromJson(Map<String, dynamic> json) {
    this.avatarUrl = json.asString('avatarUrl');
    this.hlsPlaylist = json.asString('hlsPlaylist');
    this.previewUrlThumbSmall = json.asString('previewUrlThumbSmall');
    this.status = json.asString('status');
    this.username = json.asString('username');
    this.viewersCount = json.asInt('viewersCount');
  }
}
