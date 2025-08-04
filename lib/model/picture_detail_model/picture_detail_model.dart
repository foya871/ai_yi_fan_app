import 'package:json2dart_safe/json2dart.dart';

class PictureDetailModel {
  bool? canWatch;
  String? coverImg;
  int? fakeWatchTimes;
  List<String>? imgList;
  int? imgNum;
  int? picType;
  int? portrayPicId;
  int? price;
  int? reasonType;
  bool? recommend;
  String? title;

  PictureDetailModel({
    this.canWatch,
    this.coverImg,
    this.fakeWatchTimes,
    this.imgList,
    this.imgNum,
    this.picType,
    this.portrayPicId,
    this.price,
    this.reasonType,
    this.recommend,
    this.title,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('canWatch', this.canWatch)
      ..put('coverImg', this.coverImg)
      ..put('fakeWatchTimes', this.fakeWatchTimes)
      ..put('imgList', this.imgList)
      ..put('imgNum', this.imgNum)
      ..put('picType', this.picType)
      ..put('portrayPicId', this.portrayPicId)
      ..put('price', this.price)
      ..put('reasonType', this.reasonType)
      ..put('recommend', this.recommend)
      ..put('title', this.title);
  }

  PictureDetailModel.fromJson(Map<String, dynamic> json) {
    this.canWatch = json.asBool('canWatch');
    this.coverImg = json.asString('coverImg');
    this.fakeWatchTimes = json.asInt('fakeWatchTimes');
    this.imgList = json.asList<String>('imgList', (v) => v.toString());
    this.imgNum = json.asInt('imgNum');
    this.picType = json.asInt('picType');
    this.portrayPicId = json.asInt('portrayPicId');
    this.price = json.asInt('price');
    this.reasonType = json.asInt('reasonType');
    this.recommend = json.asBool('recommend');
    this.title = json.asString('title');
  }

  static PictureDetailModel toBean(Map<String, dynamic> json) =>
      PictureDetailModel.fromJson(json);
}
