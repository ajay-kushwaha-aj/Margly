import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'external_launcher.dart';

/// Shares Margly Driver or Margly Partner referral/app invites with the official
/// branded PNG banner image + formatted text via native Android `ACTION_SEND` +
/// `FileProvider`, with graceful WhatsApp URL fallback on Web/Desktop/tests.
abstract final class MarglyShareService {
  static const MethodChannel _channel = MethodChannel('in.margly.app/share');

  static String bannerAssetPath({required bool isPartner}) => isPartner
      ? 'assets/images/share_banner_partner.png'
      : 'assets/images/share_banner_driver.png';

  static String buildReferralMessage({
    required bool isPartner,
    required bool isHi,
    required String referralCode,
    String? userName,
  }) {
    final sender = (userName != null && userName.trim().isNotEmpty)
        ? userName.trim()
        : (isHi ? 'आपके एक साथी' : 'a friend');
    if (isPartner) {
      return isHi
          ? '🔧 *Margly Partner (मैकेनिक ऐप)* — ऑफ़िशियल इनवाइट\n'
              '$sender ने आपको Margly Partner नेटवर्क से जुड़ने का निमंत्रण दिया है!\n\n'
              '✅ स्पेयर पार्ट्स पर 0% कमीशन\n'
              '✅ वेरिफ़ाइड हाईवे ट्रक रिपेयर जॉब्स\n'
              '✅ इंस्टेंट UPI पेआउट\n\n'
              '🎁 मेरा यूनिक रेफ़रल कोड: *$referralCode*\n'
              'पहली जॉब पूरी होने पर दोनों को ₹100 बोनस!\n'
              '🌐 https://margly.in/partner'
          : '🔧 *Margly Partner (Mechanic App)* — Official Invite\n'
              '$sender invited you to join Margly Partner!\n\n'
              '✅ 0% commission on spare parts\n'
              '✅ Verified highway truck repair jobs\n'
              '✅ Instant UPI payouts\n\n'
              '🎁 My unique referral code: *$referralCode*\n'
              'Both earn ₹100 credit after the first completed job!\n'
              '🌐 https://margly.in/partner';
    }
    return isHi
        ? '🚛 *Margly — Highway Truck SOS* — ऑफ़िशियल इनवाइट\n'
            '$sender ने आपको Margly ड्राइवर ऐप भेजा है!\n\n'
            '✅ 24×7 हाईवे मैकेनिक सहायता\n'
            '✅ KYC वेरिफ़ाइड मैकेनिक व डबल OTP सुरक्षा\n'
            '✅ पक्का GST इनवॉइस\n\n'
            '🎁 मेरा यूनिक रेफ़रल कोड: *$referralCode*\n'
            'पहली जॉब पूरी होने पर दोनों को ₹100 बोनस!\n'
            '🌐 https://margly.in'
        : '🚛 *Margly — Highway Truck SOS* — Official Invite\n'
            '$sender invited you to Margly Driver App!\n\n'
            '✅ 24×7 highway mechanic dispatch\n'
            '✅ KYC verified mechanics & Dual OTP safety\n'
            '✅ Transparent GST invoices\n\n'
            '🎁 My unique referral code: *$referralCode*\n'
            'Both earn ₹100 credit after the first completed job!\n'
            '🌐 https://margly.in';
  }

  /// Shares the official PNG banner alongside the formatted referral text.
  static Future<bool> shareAppReferral({
    required bool isPartner,
    required bool isHi,
    required String referralCode,
    String? userName,
    bool preferWhatsApp = true,
  }) async {
    final message = buildReferralMessage(
      isPartner: isPartner,
      isHi: isHi,
      referralCode: referralCode,
      userName: userName,
    );
    final assetPath = bannerAssetPath(isPartner: isPartner);
    final fileName = isPartner
        ? 'margly_partner_invite.png'
        : 'margly_driver_invite.png';

    final supportsNative = !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android;
    if (supportsNative) {
      try {
        final data = await rootBundle.load(assetPath);
        final bytes = data.buffer.asUint8List(
          data.offsetInBytes,
          data.lengthInBytes,
        );
        final ok = await _channel.invokeMethod<bool>('shareBanner', {
          'bytes': bytes,
          'fileName': fileName,
          'text': message,
          'preferWhatsApp': preferWhatsApp,
          'chooserTitle': isPartner
              ? 'Margly Partner शेयर करें'
              : 'Margly ऐप शेयर करें',
        });
        if (ok == true) return true;
      } on MissingPluginException {
        // Fallback below
      } on PlatformException {
        // Fallback below
      } catch (_) {
        // Fallback below
      }
    }

    return ExternalLauncher.openWhatsApp(phone: '', message: message);
  }
}
