import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ai_yi_fan_app/components/image_view.dart';
import 'package:ai_yi_fan_app/components/text_view.dart';
import 'package:ai_yi_fan_app/http/service/api_service.dart';
import 'package:ai_yi_fan_app/model/advertisements/new_ad_model.dart';
import 'package:ai_yi_fan_app/utils/ad_jump.dart';
import 'package:ai_yi_fan_app/utils/color.dart';
import 'package:ai_yi_fan_app/utils/extension.dart';

class AdTopGridView extends StatelessWidget {
  const AdTopGridView({super.key});

  Future<List<NewAdModel>> getAdData() async {
    try {
      final response = await httpInstance.get(
        url: 'sys/getSpecialAreas',
        complete: NewAdModel.fromJson,
      );
      return response ?? [];
    } catch (e) {
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NewAdModel>>(
      future: getAdData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // 数据加载中，显示占位符
          return const SizedBox.shrink();
        }
        if (snapshot.hasError) {
          // 数据加载出错，显示错误信息或占位符
          return const SizedBox.shrink();
        }
        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          // 数据加载完成且有数据，显示广告视图
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(vertical: 10.w),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 4.w,
              mainAxisSpacing: 4.w,
              childAspectRatio: 1.1,
            ),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return _buildAdItemView(snapshot.data![index]);
            },
          );
        } else {
          // 数据为空，显示占位符
          return const SizedBox.shrink();
        }
      },
    );
  }

  _buildAdItemView(NewAdModel ad) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ImageView(
          src: ad.icon ?? '',
          width: 54.w,
          height: 54.w,
          fit: BoxFit.fill,
          borderRadius: BorderRadius.circular(27.w),
        ),
        6.verticalSpace,
        TextView(
          text: ad.name ?? '',
          color: COLOR.white,
          fontSize: 10.w,
        ),
      ],
    ).onTap(() => kAdjump(ad.link, ad.id));
  }
}
