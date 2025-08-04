import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ai_yi_fan_app/components/app_bg_view.dart';
import 'package:ai_yi_fan_app/utils/color.dart';

class SearchView extends StatelessWidget {
  TextEditingController editingController;
  Function() onSearch;

  SearchView(
      {super.key, required this.editingController, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppBgView(
            height: 30.w,
            backgroundColor: COLOR.color_2D2D2D,
            radius: 15.w,
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Flex(
              direction: Axis.horizontal,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.search, color: COLOR.color_898A8E, size: 16.w),
                8.horizontalSpace,
                Expanded(
                    child: TextField(
                  style: TextStyle(color: Colors.white, fontSize: 14.w),
                  controller: editingController,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    hintText: "请输入搜索内容",
                    hintStyle:
                        TextStyle(color: COLOR.color_898A8E, fontSize: 14.w),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ))
              ],
            ),
          ),
        ),
        13.horizontalSpace,
        AppBgView(
          width: 60.w,
          height: 30.w,
          backgroundColor: COLOR.themColor,
          radius: 15.w,
          text: '搜索',
          textSize: 15.w,
          textColor: COLOR.black,
          onTap: onSearch,
        ),
        14.horizontalSpace,
      ],
    );
  }
}
