import 'package:get/get.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:ai_yi_fan_app/views/ai/common/popup/ai_wxts_image_dialog.dart';

import '../../../../components/base_refresh/base_refresh_simple_controller.dart';
import '../../../../components/popup/dialog/future_loading_dialog.dart';
import '../../../../http/api/api.dart';
import '../../../../http/service/api_code.dart';
import '../../../../model/ai/ai_models.dart';
import '../../../../services/user_service.dart';
import '../../../../utils/enum.dart';
import '../../common/ai_bytes_image.dart';
import '../../common/popup/ai_cost_gold_confirm_dialog.dart';
import '../../common/popup/ai_no_image_tips_dialog.dart';

const _pageSize = 20;
const _useObs = true;

class AiTabFaceVideoPageController
    extends BaseRefreshSimpleController<AiStencilModel> {
  @override
  bool get useObs => _useObs;

  @override
  Future<List<AiStencilModel>?> dataFetcher(int page,
      {required bool isRefresh}) {
    return Api.fetchAiFaceVideoStencil(
      page: page,
      pageSize: _pageSize,
    );
  }

  @override
  bool noMoreChecker(List resp) => resp.length < _pageSize;

  void onTapMake(AiStencilModel stencil, AiBytesImage? file) async {
    if (file == null) {
      AiNoImageTipsDialog().show();
      return;
    }
    AiWxtsImageDialog(
      onConfirm: () {
        final userService = Get.find<UserService>();
        final costType = userService.checkAiCost(
          // costAiMovie: Consts.aiFaceVideoCostCount, // 没有AiMovie
          costGold: stencil.amount,
        );
        if (costType == AiCostType.fail) {
          ApiCode.defaultGoldLackHandler();
        } else if (costType == AiCostType.gold) {
          AiCostGoldConfirmDialog.faceVideo(
            stencil.amount,
            onConfirm: () => _onMakeConfirm(stencil, file),
          ).show();
        } else {
          _onMakeConfirm(stencil, file);
        }
      },
    ).show();
  }

  void _onMakeConfirm(AiStencilModel stencil, AiBytesImage file) async {
    final future = Api.createAiFaceVideoOrder(stencil.stencilId, file.bytes);
    final resp = await FutureLoadingDialog(future, tips: '上传中...').showUnsafe();
    ApiCode.handle(
      resp,
      successToast: '提交成功',
      onSuccess: Get.untilNamed(Routes.aiHome),
    );
  }
}
