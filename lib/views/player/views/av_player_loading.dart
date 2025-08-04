/*
 * @Author: wdz
 * @Date: 2025-03-28 09:02:10
 * @LastEditTime: 2025-07-18 15:06:13
 * @LastEditors: wdz
 * @Description: 
 * @FilePath: /ai_yi_fan_app/lib/views/player/views/av_player_loading.dart
 */
import 'package:flutter/material.dart';
import 'package:ai_yi_fan_app/generate/app_image_path.dart';

class AvPlayerLoading extends StatelessWidget {
  const AvPlayerLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        AppImagePath.player_loading,
        width: 90,
        height: 90,
      ),
    );
  }
}
