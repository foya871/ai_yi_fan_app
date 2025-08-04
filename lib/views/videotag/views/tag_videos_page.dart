import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../components/base_refresh/base_refresh_simple_widget.dart';
import '../../../components/grid_view/heighted_grid_view.dart';
import '../../../components/short_widget/video_base_cell.dart';
import '../../../utils/extension.dart';
import '../controllers/tag_videos_page_controller.dart';

class TagVideosPage extends GetView<TagVideosPageController> {
  const TagVideosPage({super.key});

  Widget _buildBody() => CustomScrollView(
        slivers: [
          Obx(() {
            final data = controller.data;
            final dataInited = controller.dataInited;
            return HeightedGridView.sliver(
              crossAxisCount: 2,
              itemCount: data.length,
              rowSepratorBuilder: (ctx, i) => 10.verticalSpaceFromWidth,
              itemBuilder: (ctx, i) => (controller.short == true ||
                      controller.classify?.isShort == true)
                  ? VideoBaseCell.bigVertical(video: data[i])
                  : VideoBaseCell.small(video: data[i]),
              noData: dataInited,
            );
          })
        ],
      ).baseMarginHorizontal;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(controller.tag.tagsTitle)),
        body: BaseRefreshSimpleWidget(
          controller,
          child: _buildBody(),
        ),
      );
}
