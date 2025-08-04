/*
 * @Author: ziqi jhzq12345678
 * @Date: 2024-08-27 14:36:38
 * @LastEditors: wangdazhuang
 * @LastEditTime: 2025-02-20 15:42:03
 * @FilePath: /ai_yi_fan_app/lib/components/no_more/no_data_scroll_view.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';
import 'package:ai_yi_fan_app/utils/color.dart';

///无数据时，可下拉刷新
class NoDataScrollView extends StatelessWidget {
  final String tips;

  const NoDataScrollView({super.key, this.tips = '空空如也～～～'});

  const NoDataScrollView.empty({super.key}) : tips = '空空如也～～～';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        double currentHeight = constraints.maxHeight;
        return SingleChildScrollView(
          child: Container(
              alignment: Alignment.center,
              width: double.infinity,
              height: currentHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(AppImagePath.icon_empty, width: 100.w),
                  Text(
                    tips,
                    style: TextStyle(
                        color: COLOR.hexColor('#666666'), fontSize: 14.w),
                  )
                ],
              )),
        );
      },
    );
  }
}
