import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:news_app_clean_architecture_bloc/core/constant/app_colors.dart';


class CustomBackButton extends StatelessWidget {
  const CustomBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
      },
      customBorder: const CircleBorder(), // Match the shape
      splashColor: AppColors.whiteColor.withValues(alpha: .2),
      highlightColor: AppColors.whiteColor.withValues(alpha: .2),
      child:  Padding(
        padding: EdgeInsets.all(6.0), // Increase tap area
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.blackColor.withAlpha(50)
          ),
          child: Icon(
            CupertinoIcons.back,
            color: AppColors.whiteColor,
          ),
        ),
      ),
    );
  }
}