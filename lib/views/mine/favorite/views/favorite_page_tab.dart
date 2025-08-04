/*
 * @Author: wangdazhuang
 * @Date: 2025-02-19 09:03:23
 * @LastEditTime: 2025-02-20 16:03:44
 * @LastEditors: wangdazhuang
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/mine/favorite/views/favorite_page_tab.dart
 */
import 'package:ai_yi_fan_app/components/tab_bar_indicator/easy_fixed_indicator.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/views/mine/favorite/views/mine_favorite_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FavoriteTabPage extends StatelessWidget {
  FavoriteTabPage({super.key});

  final List tabs = ['长视频', '短视频'];

  Widget initList(String v) {
    return MineFavoritePage(title: v);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: TabBarView(
          children: tabs.map((v) {
            return initList(v);
          }).toList(),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text("我的喜欢",
          textAlign: TextAlign.center,
          style: TextStyle(
            color: COLOR.hexColor("#ffffff"),
            fontSize: 18.w,
            fontWeight: FontWeight.w600,
          )),
      bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: TabBar(
              tabAlignment: TabAlignment.center,
              isScrollable: false,
              labelColor: COLOR.hexColor('#ffffff'),
              unselectedLabelColor: COLOR.hexColor('#ffffff'),
              indicatorColor: COLOR.hexColor('ff9000'),
              labelStyle:
                  TextStyle(fontSize: 17.w, fontWeight: FontWeight.w600),
              unselectedLabelStyle:
                  TextStyle(fontSize: 17.w, fontWeight: FontWeight.w600),
              dividerColor: Colors.transparent,
              indicatorPadding: EdgeInsets.only(bottom: 2.w),
              indicator: EasyFixedIndicator(
                  color: COLOR.color_1DACEC,
                  width: 20.w,
                  height: 3.w,
                  borderRadius: BorderRadius.circular(2)),
              tabs: tabs.map((v) => Tab(text: v)).toList())),
    );
  }
}
