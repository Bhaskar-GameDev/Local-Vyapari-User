import '../../app/env/app_env.dart';

enum CloudinaryImagePreset {
  productThumb,
  productHero,
  offerBanner,
  shopLogo,
}

class CloudinaryImage {
  const CloudinaryImage._();

  static String build(String rawUrl, CloudinaryImagePreset preset) {
    if (rawUrl.isEmpty || !rawUrl.contains(AppEnv.cloudinaryBaseUploadSegment)) {
      return rawUrl;
    }

    final transformation = switch (preset) {
      CloudinaryImagePreset.productThumb =>
        'f_auto,q_auto,w_240,h_240,c_fill,dpr_auto',
      CloudinaryImagePreset.productHero =>
        'f_auto,q_auto,w_900,h_900,c_limit,dpr_auto',
      CloudinaryImagePreset.offerBanner =>
        'f_auto,q_auto,w_1080,h_420,c_fill,dpr_auto',
      CloudinaryImagePreset.shopLogo =>
        'f_auto,q_auto,w_160,h_160,c_thumb,dpr_auto',
    };

    return rawUrl.replaceFirst(
      AppEnv.cloudinaryBaseUploadSegment,
      '${AppEnv.cloudinaryBaseUploadSegment}$transformation/',
    );
  }
}

