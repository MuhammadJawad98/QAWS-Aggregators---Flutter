import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../utils/formatters.dart';

class RiyalAmount extends StatelessWidget {
  const RiyalAmount({
    super.key,
    required this.value,
    this.style,
    this.iconSize,
  });

  final double value;
  final TextStyle? style;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final textStyle = style ?? DefaultTextStyle.of(context).style;
    final size = iconSize ?? ((textStyle.fontSize ?? 16) * 1.05);
    final color = textStyle.color ?? IconTheme.of(context).color;

    return Semantics(
      label: AppFormatters.currency(value),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorFiltered(
            colorFilter: ColorFilter.mode(
              color ?? const Color(0xFF10211F),
              BlendMode.srcIn,
            ),
            child: Image.asset(
              AppConstants.riyalAsset,
              width: size,
              height: size,
              cacheWidth: 96,
              filterQuality: FilterQuality.high,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            AppFormatters.amount(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ],
      ),
    );
  }
}
