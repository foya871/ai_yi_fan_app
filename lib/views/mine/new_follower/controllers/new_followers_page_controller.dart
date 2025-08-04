import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/base_refresh/base_refresh_controller.dart';
import 'package:ai_yi_fan_app/components/base_refresh/base_refresh_page_counter.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/mine/message_conter_model.dart';

class NewFollowersPageController extends BaseRefreshController
    with BaseRefreshPageCounter {
  RxList<MessageConterModel> newFanlist = <MessageConterModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    initDatas();
  }

  void initDatas() {
    getNewFollowers();
  }

  @override
  Future<IndicatorResult> onRefresh() async {
    resetPage();
    newFanlist.clear();
    return await fetchDataByTitle();
  }

  @override
  Future<IndicatorResult> onLoad() async {
    return await fetchDataByTitle();
  }

  Future<IndicatorResult> fetchDataByTitle() async {
    try {
      return await getNewFollowers();
    } catch (e) {
      return IndicatorResult.fail;
    }
  }

  Future<IndicatorResult> getNewFollowers() async {
    try {
      final response = await httpInstance.get(
          url: 'information/user/notice',
          queryMap: {
            'informationType': 5,
            'page': page,
            'pageSize': 20,
          },
          complete: MessageConterModel.fromJson);
      if (response != null) {
        newFanlist.addAll(response);
        return IndicatorResult.success;
      }
      return IndicatorResult.noMore;
    } catch (e) {
      return IndicatorResult.fail;
    }
  }

  Future<IndicatorResult> follwers({required int toUserId}) async {
    try {
      final response = await httpInstance.post(
        url: 'user/attention',
        body: {
          'toUserId': toUserId,
        },
      );
      if (response != null) {}
      return IndicatorResult.success;
    } catch (e) {
      return IndicatorResult.fail;
    }
  }

  Future<IndicatorResult> follwersCancel({required int toUserId}) async {
    try {
      final response = await httpInstance.post(
        url: 'user/attention/cancel',
        body: {
          'toUserId': toUserId,
        },
      );
      if (response != null) {}
      return IndicatorResult.success;
    } catch (e) {
      return IndicatorResult.fail;
    }
  }
}
