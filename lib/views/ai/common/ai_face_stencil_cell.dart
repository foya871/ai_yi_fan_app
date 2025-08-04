import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/utils/color.dart';

import '../../../assets/styles.dart';
import '../../../components/image_view.dart';
import '../../../model/ai/ai_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../utils/extension.dart';

///
/// 一个stencil
///

class AiFaceStencilCell extends StatelessWidget {
  static final veticalImageHeight = 211.w;
  static final verticalHeight = veticalImageHeight + 23.w;
  static final horizontalImageHeight = 90.w;
  static final horizontalHeight = horizontalImageHeight + 23.w;

  final AiStencilModel model;
  final double width;
  final double? height;
  final double? imageHeight;
  final double hotLeftDistance;
  final double hotTopDistance;
  final VoidCallback? onTap;

  AiFaceStencilCell.horizontal(this.model, {super.key, this.onTap})
      : width = 162.5.w,
        height = horizontalHeight,
        imageHeight = horizontalImageHeight,
        hotLeftDistance = 5.w,
        hotTopDistance = 6.w;

  AiFaceStencilCell.vertical(this.model, {super.key, this.onTap})
      : width = 162.5.w,
        height = verticalHeight,
        imageHeight = veticalImageHeight,
        hotLeftDistance = 5.w,
        hotTopDistance = 6.w;

  AiFaceStencilCell.auto(this.model, {super.key, this.onTap})
      : width = 182.w,
        height = null,
        imageHeight = null,
        hotLeftDistance = 5.w,
        hotTopDistance = 6.w;

  Widget _buildCover() => Stack(
        children: [
          ImageView(
            src: model.originalImg,
            width: width,
            height: imageHeight,
            borderRadius: Styles.borderRadius.all(8.w),
          ),
          if (model.isVideo)
            Positioned.fill(
              child: Center(
                child: Image.asset(
                  AppImagePath.ai_home_play,
                  width: 30.w,
                  height: 24.w,
                ),
              ),
            )
        ],
      );

  Widget _buildName() => Text(
        model.stencilName,
        maxLines: 1,
        style: TextStyle(
          fontSize: 13.w,
          overflow: TextOverflow.ellipsis,
          color: COLOR.white,
        ),
      );

  Widget _buildImageStack() => Stack(
        children: [
          _buildCover(),
        ],
      );

  Widget _buildBody() => SizedBox(
        width: width,
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildImageStack().onTap(onTap),
            Align(alignment: Alignment.bottomLeft, child: _buildName()),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => _buildBody();
}
