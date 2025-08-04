/*
 * @Author: wangdazhuang
 * @Date: 2025-02-22 13:30:34
 * @LastEditTime: 2025-02-24 14:45:51
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/shi_pin/common/base/shi_pin_tag_cell.dart
 */
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../assets/styles.dart';
import '../../../../model/tag/tags_model.dart';
import '../../../../utils/extension.dart';

class ShiPinTagCell extends StatelessWidget {
  final TagsModel model;
  final int? selectedId;
  final VoidCallback? onTap;

  const ShiPinTagCell(this.model,
      {super.key, required this.selectedId, this.onTap});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.w),
        decoration: BoxDecoration(
          borderRadius: Styles.borderRadius.all(16.w),
          color: const Color(0xff2b2c3a),
          border: Border.all(
            color: selectedId == model.tagsId
                ? const Color(0xff01bdfc)
                : const Color(0xff2b2c3a),
            width: 1.w,
          ),
        ),
        child: Text(
          model.tagsTitle,
          style: TextStyle(
            color: selectedId == model.tagsId
                ? const Color(0xff1dacec)
                : const Color(0xff808089),
            fontSize: 13.sp,
          ),
        ),
      ).onTap(onTap);
}
