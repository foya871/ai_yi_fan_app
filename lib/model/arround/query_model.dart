class QueryModel {
  ///开启或关闭筛选

  bool enableQuery;
  String? bodyShape;
  String? cityName;
  String? provinces;
  String? emotion;
  int endAge = 70;
  int endHeight = 220;
  int endWeight = 220;
  String? intention;
  int loadType;
  String? prefer;
  int startAge = 0;
  int startHeight = 0;
  int startWeight = 0;

  QueryModel(
      {required this.enableQuery,
      required this.loadType,
      this.bodyShape,
      this.cityName,
      this.emotion,
      this.endAge = 70,
      this.endHeight = 220,
      this.endWeight = 220,
      this.intention,
      this.prefer,
      this.startAge = 0,
      this.startHeight = 0,
      this.startWeight = 0,
      this.provinces});
}
