import 'package:ai_yi_fan_app/components/community_cell/community_cell.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/routes/routes.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/views/player/views/comment_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'post_details_page_controller.dart';

///帖子详情
class PostDetailsPage extends GetView<PostDetailsPageController> {
  const PostDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("帖子详情"),
      ),
      body: _bodyView(),
    );
  }

  _bodyView() {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          Obx(() => CommunityCell(
                model: controller.dynamicModel.value,
                isDetail: true,
                imageOnTap: (images, index) =>
                    Get.toImageViewer(images, currentIndex: index),
              )).sliverBox,
          SliverAppBar(
            backgroundColor: COLOR.scaffoldBg,
            pinned: true,
            expandedHeight: 0,
            automaticallyImplyLeading: false,
            centerTitle: false,
            title: Obx(() => TextView(
                  text:
                      "全部评论(${controller.dynamicModel.value.commentNum ?? 0})",
                  fontSize: 16.w,
                  color: COLOR.white,
                )),
          ),
        ];
      },
      body: PlayCommentList(
        dynamicId: controller.dynamicId,
        type: CommentTypeEnumValue.circle,
      ),
    );
  }
}
