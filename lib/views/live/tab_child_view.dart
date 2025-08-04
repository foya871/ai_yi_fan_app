import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:ai_yi_fan_app/components/ad_banner/ad_banner.dart';
import 'package:ai_yi_fan_app/components/app_bg_view.dart';
import 'package:ai_yi_fan_app/components/diolog/loading/loading_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/http/api/api.dart';
import 'package:ai_yi_fan_app/model/lives_model.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/enum.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../utils/color.dart';
import '../../utils/timer_utils.dart';

class TabChildView extends StatefulWidget {
  final int tabIndex;

  const TabChildView({super.key, required this.tabIndex});

  @override
  State<TabChildView> createState() => _TabChildViewState();
}

class _TabChildViewState extends State<TabChildView> {
  final String taskId = 'live_list';

  EasyRefreshController controller = EasyRefreshController();

  RxList<Girls> list1 = <Girls>[].obs;
  RxList<Girls> list2 = <Girls>[].obs;
  RxList<Girls> list3 = <Girls>[].obs;
  RxList<Girls> list4 = <Girls>[].obs;

  @override
  void initState() {
    super.initState();
    initData();
  }

  @override
  dispose() {
    super.dispose();
    stopTimer();
  }

  initData() {
    LoadingView.singleton.wrapWidget(
        context: Get.context!,
        asyncFunction: () async {
          await getLiveData();
        });
  }

  startTimer() {
    TimerUtils.instance.startTimer(
        taskId: "${taskId}_${widget.tabIndex}",
        intervalSeconds: 60,
        resetIfExists: true,
        onTimerTick: (int elapsedSeconds) {
          getLiveData();
        });
  }

  stopTimer() {
    TimerUtils.instance.cancelTimer("${taskId}_${widget.tabIndex}");
  }

  getLiveData() async {
    final response = await Api.getLivesData(type: widget.tabIndex);

    if (response != null) {
      final value = response.girls ?? [];
      list1.clear();
      list2.clear();
      list3.clear();
      list4.clear();
      if (value.isNotEmpty) {
        for (int i = 0; i < value.length; i++) {
          if (i < 4) {
            list1.add(value[i]);
          } else if (i < 10) {
            list2.add(value[i]);
          } else if (i < 16) {
            list3.add(value[i]);
          } else {
            list4.add(value[i]);
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 1,
          child: VisibilityDetector(
            key: const ValueKey("live_page"),
            onVisibilityChanged: (info) {
              if (info.visibleFraction == 1.0) {
                startTimer();
              } else {
                stopTimer();
              }
            },
            child: Container(
              height: 1.w,
              color: COLOR.transparent,
            ),
          ),
        ),
        Expanded(
          child: EasyRefresh(
            controller: controller,
            onRefresh: () async {
              getLiveData();
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ///广告banner
                    10.verticalSpace,
                    const AdBanner(adress: AdPlaceNameEnum.INDEXBANNER),
                    20.verticalSpace,
                    ImageView(src: AppImagePath.live_hint_1, height: 25.w),
                    5.verticalSpace,
                    Obx(() => list1.isNotEmpty
                        ? GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list1.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 7.w,
                              crossAxisSpacing: 7.w,
                              childAspectRatio: 1.11,
                            ),
                            itemBuilder: (context, index) =>
                                _buildItemView(list1[index], 162.w, 144.w),
                          )
                        : const SizedBox.shrink()),
                    15.verticalSpace,
                    ImageView(src: AppImagePath.live_hint_2, height: 25.w),
                    5.verticalSpace,
                    Obx(() => list2.isNotEmpty
                        ? GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list2.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 7.w,
                              crossAxisSpacing: 7.w,
                            ),
                            itemBuilder: (context, index) {
                              return _buildItemView(list2[index], 106.w, 106.w);
                            },
                          )
                        : const SizedBox.shrink()),
                    15.verticalSpace,
                    ImageView(src: AppImagePath.live_hint_3, height: 25.w),
                    5.verticalSpace,
                    SizedBox(
                      height: 131.w,
                      child: Obx(() => list3.isNotEmpty
                          ? ListView.separated(
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics: const BouncingScrollPhysics(),
                              itemCount: list3.length,
                              itemBuilder: (context, index) =>
                                  _buildItemView(list3[index], 234.w, 131.w),
                              separatorBuilder: (context, index) =>
                                  7.horizontalSpace,
                            )
                          : const SizedBox.shrink()),
                    ),
                    15.verticalSpace,
                    ImageView(src: AppImagePath.live_hint_4, height: 25.w),
                    5.verticalSpace,
                    Obx(() => list4.isNotEmpty
                        ? GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: list4.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 7.w,
                              crossAxisSpacing: 7.w,
                              childAspectRatio: 1.75,
                            ),
                            itemBuilder: (context, index) =>
                                _buildItemView(list4[index], 162.w, 90.w),
                          )
                        : const SizedBox.shrink()),
                    20.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  _buildItemView(Girls item, double width, double height) {
    return AppBgView(
      onTap: () => Get.toLivePlay(item),
      width: width,
      height: height,
      radius: 10.w,
      child: Stack(
        children: [
          ImageView(
            src: item.previewUrlThumbSmall ?? '',
            width: width,
            height: height,
            fit: BoxFit.cover,
            borderRadius: BorderRadius.circular(10.w),
          ),
          Positioned(
              top: 6.w,
              right: 6.w,
              child: Row(
                children: [
                  Icon(
                    Icons.radio_button_checked_outlined,
                    size: 10.w,
                    color: Colors.greenAccent,
                  ),
                  TextView(text: '直播中', color: Colors.white, fontSize: 10.w),
                ],
              )),
          Positioned(
              bottom: 6.w,
              left: 6.w,
              child: TextView(
                text: item.username ?? '',
                color: Colors.white,
                fontSize: 10.w,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )),
          Positioned(
              bottom: 6.w,
              right: 6.w,
              child: Row(
                children: [
                  Icon(
                    Icons.group,
                    size: 10.w,
                    color: Colors.white,
                  ),
                  TextView(text: '直播中', color: Colors.white, fontSize: 10.w),
                ],
              )),
        ],
      ),
    );
  }
}
