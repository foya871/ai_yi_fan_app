import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/base_refresh/base_refresh_simple_controller.dart';
import 'package:ai_yi_fan_app/http/api/api.dart';
import 'package:ai_yi_fan_app/model/classify/classify_models.dart';
import 'package:ai_yi_fan_app/model/tag/tags_model.dart';
import 'package:ai_yi_fan_app/model/video_base_model.dart';
import 'package:ai_yi_fan_app/utils/utils.dart';

const _useObs = true;
const _pageSize = 60;

class TagVideosPageController
    extends BaseRefreshSimpleController<VideoBaseModel> {
  late final ClassifyModel? classify;
  late final TagsModel tag;
  late final bool? short;

  @override
  bool get useObs => _useObs;

  @override
  Future<List<VideoBaseModel>?> dataFetcher(int page,
      {required bool isRefresh}) {
    return Api.fetchVideosByClassify(
      classifyId: classify?.classifyId,
      page: page,
      pageSize: _pageSize,
      tagsId: [tag.tagsId],
    );
  }

  @override
  bool noMoreChecker(List<VideoBaseModel> resp) => resp.length < _pageSize;

  @override
  void onInit() {
    classify = Utils.asType<ClassifyModel>(Get.arguments?['classify']);
    tag = Utils.asType<TagsModel>(Get.arguments?['tag'])!;
    short = Utils.asType<bool>(Get.arguments?['short']);
    super.onInit();
  }
}
