import 'package:json2dart_safe/json2dart.dart';

class PictureCellModel {
  String? coverImg;
  int? imgNum;
  int? picType;
  int? portrayPicId;
  int? price;
  String? title;

  PictureCellModel({
    this.coverImg,
    this.imgNum,
    this.picType,
    this.portrayPicId,
    this.price,
    this.title,
  });

  Map<String, dynamic> toJson() {
    return Map<String, dynamic>()
      ..put('coverImg', this.coverImg)
      ..put('imgNum', this.imgNum)
      ..put('picType', this.picType)
      ..put('portrayPicId', this.portrayPicId)
      ..put('price', this.price)
      ..put('title', this.title);
  }

  PictureCellModel.fromJson(Map<String, dynamic> json) {
    this.coverImg = json.asString('coverImg');
    this.imgNum = json.asInt('imgNum');
    this.picType = json.asInt('picType');
    this.portrayPicId = json.asInt('portrayPicId');
    this.price = json.asInt('price');
    this.title = json.asString('title');
  }

  static PictureCellModel toBean(Map<String, dynamic> json) =>
      PictureCellModel.fromJson(json);
}
