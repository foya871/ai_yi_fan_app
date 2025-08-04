part of 'api.dart';

extension ApiLive on _Api {
  ///获取直播列表数据
  Future<LivesModel?> getLivesData({
    bool? isHot,
    int? type,
  }) async {
    Map<String, dynamic> queryMap = {};
    if (isHot != null) {
      queryMap['isHot'] = isHot;
    }
    if (type != null) {
      queryMap['type'] = type;
    }
    try {
      final resp = await httpInstance.get(
        url: 'live/list',
        queryMap: queryMap,
        complete: LivesModel.fromJson,
      );
      return resp;
    } catch (e) {
      return null;
    }
  }
}
