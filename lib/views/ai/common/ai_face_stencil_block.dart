import 'package:ai_yi_fan_app/utils/enum.dart';

import '../../../model/ai/ai_models.dart';
import 'ai_face_stencil_cell.dart';
import 'package:flutter/material.dart';

///
/// 三个stencil, 超过3个后面的不会生效
///
class AiFaceStencilBlock extends StatelessWidget {
  static const showModelCountMax = 3;
  final List<AiStencilModel> models;
  final ValueCallback<int>? onTap;

  const AiFaceStencilBlock(this.models, {super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (models.isEmpty) {
      return const SizedBox.shrink();
    }
    final first =
        AiFaceStencilCell.vertical(models.first, onTap: () => onTap?.call(0));
    Widget? second = models.length >= 2
        ? AiFaceStencilCell.horizontal(models[1], onTap: () => onTap?.call(1))
        : null;
    Widget? third = models.length >= 3
        ? AiFaceStencilCell.horizontal(models[2], onTap: () => onTap?.call(2))
        : null;
    final columnChildren = <Widget>[];
    if (second != null) columnChildren.add(second);
    if (third != null) columnChildren.add(third);

    return SizedBox(
      height: AiFaceStencilCell.verticalHeight,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          first,
          if (columnChildren.isNotEmpty)
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: columnChildren,
            )
        ],
      ),
    );
  }
}
