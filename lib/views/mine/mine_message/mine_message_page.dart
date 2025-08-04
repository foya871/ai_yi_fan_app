import 'package:ai_yi_fan_app/assets/styles.dart';
import 'package:ai_yi_fan_app/components/app_bar/app_bar_view.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/model/message/mine_message_model.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import '../../../../components/no_more/no_data.dart';
import '../../../generate/app_image_path.dart';
import 'mine_message_page_controller.dart';

class MineMessagePage extends GetView<MineMessagePageController> {
  const MineMessagePage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: COLOR.color_161616,
      appBar: AppBarView(
        titleText: "我的消息",
      ),
      body: EasyRefresh(
        refreshOnStart: true,
        controller: controller.refreshController,
        onRefresh: () {
          controller.onRefresh();
        },
        onLoad: () {
          controller.onLoad();
        },
        child: PagedListView<int, MineMessageModel>(
          padding: EdgeInsets.only(top: 20.w, left: 14.w, right: 14.w),
          addAutomaticKeepAlives: true,
          pagingController: controller.pagingControllers,
          builderDelegate: PagedChildBuilderDelegate<MineMessageModel>(
            firstPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            newPageProgressIndicatorBuilder: (context) =>
                const SizedBox.shrink(),
            noMoreItemsIndicatorBuilder: (context) => const SizedBox.shrink(),
            noItemsFoundIndicatorBuilder: (context) => const NoData(),
            itemBuilder: (context, item, index) {
              return Container(
                margin: EdgeInsets.only(bottom: 24.w),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ImageView(
                      src: "${item.producerLogo}",
                      width: 44.w,
                      height: 44.w,
                      borderRadius: BorderRadius.circular(44.w),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextView(
                          text: "${item.producerName}",
                          color: COLOR.white,
                          fontSize: 16.w,
                        ),
                        TextView(
                          text: "${item.createdAt}",
                          color: COLOR.white,
                          fontSize: 12.w,
                        ).marginOnly(top: 2.w, bottom: 6.w),
                        TextView(
                          text: "${item.content}",
                          color: COLOR.white.withOpacity(0.67),
                          fontSize: 14.w,
                        ),
                        Container(
                          width: 277.w,
                          height: 60.w,
                          margin: EdgeInsets.only(top: 10.w, bottom: 10.w),
                          padding: EdgeInsets.only(left: 8.w, right: 8.w),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4.w),
                              color: Color.fromRGBO(255, 255, 255, 0.1)),
                          child: Row(
                            children: [
                              ImageView(
                                src: "${item.quoteMsg?.quoteSubImg}",
                                width: 50.w,
                                height: 50.w,
                                borderRadius: BorderRadius.circular(4.w),
                              ),
                              TextView(
                                text: "${item.quoteMsg?.quoteSubContent}",
                                color: COLOR.white.withOpacity(0.6),
                                fontSize: 14.w,
                              ).paddingLeft(8)
                            ],
                          ),
                        ),
                        Container(
                          height: 27.w,
                          width: 57.w,
                          alignment: Alignment.center,
                          // padding: EdgeInsets.only(left: 4.w, right: 4.w),
                          decoration: const BoxDecoration(
                              image: DecorationImage(
                            image: AssetImage(AppImagePath.mine_msg_return),
                          )),
                          child: TextView(
                            text: "回复",
                            style:
                                kTextStyle(COLOR.color_1DACEC, fontsize: 12.w),
                          ),
                        )
                      ],
                    ).marginLeft(10.w)
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
