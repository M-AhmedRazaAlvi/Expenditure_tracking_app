import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/KeysConstant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';

Widget appAssetImage(String? path, double? width, double? height,
    {Color? imageColor,
    Color? svgColor,
    bool showLoadingShimmers = true,
    bool showLoading = true,
    bool showErrorWidget = true,
    Color? svgBackgroundColor,
    shimmerBackgroundColor,
    Alignment alignment = Alignment.center,
    BoxFit? svgBoxFit,BoxFit? boxFit}) {
  String imageType = path != null && path.isNotEmpty ? path.substring(path.length - 3) : "";

  return (path != null && path.isNotEmpty && path.length > 4)
      ? path.substring(path.length - 3) == 'svg'
          ? Material(
              color: svgBackgroundColor ?? Colors.transparent,
              child: SvgPicture.asset(path ?? "",
                  fit: svgBoxFit ?? BoxFit.contain,
                  width: width,
                  alignment: alignment,
                  color: svgColor,
                  height: height,
                  placeholderBuilder: (BuildContext context) => showLoadingShimmers
                      ? Shimmer.fromColors(
                          direction: ShimmerDirection.ltr,
                          baseColor: Colors.grey[400]!,
                          highlightColor: Colors.grey,
                          child: Container(
                            alignment: Alignment.center,
                            color: shimmerBackgroundColor ?? Colors.grey,
                            child: Text(
                              KeysConstant.appName,
                            ),
                          ),
                        )
                      : Center(child: CircularProgressIndicator())),
            )
          : Image.asset(
              path,
              fit: boxFit,
              width: width,
              alignment: alignment,
              color: imageColor,
              height: height,
              errorBuilder: (context, url, error) => showErrorWidget
                  ? Image.asset(
                      AssetsImages.noImageIcon,
                      height: height,
                      width: width,
                    )
                  : SizedBox(),
            )
      : SizedBox();
}
