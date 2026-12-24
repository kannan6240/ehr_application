// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:like_button/like_button.dart';

class YourDRSLikeButton extends StatelessWidget {
  const YourDRSLikeButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      mouseCursor: SystemMouseCursors.click,
      child: LikeButton(
        likeBuilder: (bool isLiked) {
          return Icon(
            isLiked
                ? IconsaxPlusBold.heart
                : IconsaxPlusLinear.heart,
            color: isLiked ? Colors.redAccent : Colors.grey,
          );
        },
      ),
    );
  }
}
