import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/margly_strings.dart';
import '../services/external_launcher.dart';
import '../theme/margly_theme.dart';
import 'common_widgets.dart';

enum MarglyFaqCategory {
  all('All', 'सभी', Icons.grid_view_rounded),
  basics('Getting Started', 'शुरुआत', Icons.rocket_launch_outlined),
  sos('SOS & Dispatch', 'SOS और डिस्पैच', Icons.sos_rounded),
  otpSafety('OTP & Safety', 'OTP और सुरक्षा', Icons.verified_user_outlined),
  billing('Billing & GST', 'बिल और GST', Icons.receipt_long_outlined),
  plans('Plans & Commission', 'प्लान व कमीशन', Icons.workspace_premium_outlined),
  partner('Partner & KYC', 'मैकेनिक व KYC', Icons.build_outlined),
  privacy('Account & Privacy', 'खाता व प्राइवेसी', Icons.shield_outlined);

  final String labelEn;
  final String labelHi;
  final IconData icon;
  const MarglyFaqCategory(this.labelEn, this.labelHi, this.icon);
}

class MarglyFaqItem {
  final MarglyFaqCategory category;
  final String qHi;
  final String qEn;
  final String aHi;
  final String aEn;

  const MarglyFaqItem({
    required this.category,
    required this.qHi,
    required this.qEn,
    required this.aHi,
    required this.aEn,
  });
}

/// Complete bilingual (Hindi & English) FAQ repository covering every Margly flow.
abstract final class MarglyFaqCatalog {
  static const List<MarglyFaqItem> all = [
    // --- Getting Started ---
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'Margly ऐप क्या है और यह कैसे काम करता है?',
      qEn: 'What is Margly and how does it work?',
      aHi: 'Margly भारतीय हाइवे पर ट्रक ड्राइवरों, फ़्लीट मालिकों और वेरिफ़ाइड मैकेनिकों को जोड़ने वाला ऑन-डिमांड ब्रेकडाउन प्लेटफ़ॉर्म है। ड्राइवर कुछ ही सेकंड में SOS भेजते हैं, और 15–60 km के दायरे में सबसे नज़दीकी उपलब्ध मैकेनिक लाइव ETA व पारदर्शी बिलिंग के साथ मदद के लिए पहुँचता है।',
      aEn: 'Margly is an on-demand highway breakdown marketplace connecting truck drivers, fleet owners, and verified mechanics across India. Drivers send an SOS in seconds, and nearby available mechanics respond with live ETA and transparent quotes.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'क्या Margly ऐप धीमे इंटरनेट (2G/3G) पर चलता है?',
      qEn: 'Does Margly work on slow highway 2G/3G networks?',
      aHi: 'हाँ। ऐप कम नेटवर्क के लिए डिज़ाइन किया गया है। फ़ोटो अपने-आप 200 KB से कम में कंप्रेस होते हैं और "लो-2G डेटा सेवर" चालू रहता है ताकि हाइवे पर भी SOS व लोकेशन आसानी से पहुँच जाए।',
      aEn: 'Yes. Margly is built for weak highway connectivity. Photos compress automatically below 200 KB with Low-2G Data Saver enabled so SOS alerts and locations transmit smoothly.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'ऐप की भाषा हिंदी और इंग्लिश में कैसे बदलें?',
      qEn: 'How do I switch between Hindi and English?',
      aHi: 'ऊपर दाएँ कोने में भाषा बटन (हिंदी / English) दबाएँ, या Profile → Settings → "ऐप की भाषा" से कभी भी बदल सकते हैं।',
      aEn: 'Tap the language toggle pill in the top-right corner, or go to Profile → Settings → App language anytime.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'कौन-कौन से ट्रक और गाड़ियाँ Margly पर सपोर्टेड हैं?',
      qEn: 'Which truck types are supported on Margly?',
      aHi: 'Mini / Pickup, 6-Wheeler, 10-Wheeler, 12-Wheeler, 14-Wheeler, और Trailer / Container सभी कमर्शियल गाड़ियाँ सपोर्टेड हैं।',
      aEn: 'Mini / Pickup, 6-Wheeler, 10-Wheeler, 12-Wheeler, 14-Wheeler, and Trailer / Container commercial vehicles are all supported.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'मैं नया यूज़र हूँ, ऐप चलाना कहाँ से सीखूँ?',
      qEn: 'I am new — where can I learn how to use the app?',
      aHi: 'Profile टैब खोलें — सबसे ऊपर ही "ट्यूटोरियल (Tutorials)" सेक्शन है, जहाँ छोटे वीडियो स्लॉट और आसान स्टेप-बाय-स्टेप गाइड हिंदी और इंग्लिश दोनों में दिए गए हैं।',
      aEn: 'Open the Profile tab — the very first section is "Tutorials & Guides" with short video slots and simple step-by-step instructions in both Hindi and English.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.basics,
      qHi: 'Margly का इस्तेमाल करने के लिए न्यूनतम आयु क्या है?',
      qEn: 'What is the minimum age to use Margly?',
      aHi: 'Margly केवल 18 वर्ष या उससे अधिक आयु के लाइसेंसधारी ड्राइवरों, फ़्लीट मालिकों और वयस्क मैकेनिकों के लिए है।',
      aEn: 'Margly is strictly for adults aged 18 years and older (licensed drivers, fleet owners, and adult workshop mechanics).',
    ),

    // --- SOS & Dispatch ---
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'हाइवे पर ट्रक ख़राब होने पर SOS कैसे भेजें?',
      qEn: 'How do I send an SOS request when my truck breaks down?',
      aHi: 'होम स्क्रीन पर (1) अपनी समस्या का आइकन चुनें (टायर, इंजन, एयर ब्रेक, बैटरी, इलेक्ट्रिकल, डीज़ल, क्लच या टोइंग), (2) ट्रक साइज़ व हाइवे साइड चुनें, (3) सेवा स्पीड (सामान्य/इमरजेंसी) देखें, और बड़ा नारंगी "नज़दीकी मैकेनिक खोजें" बटन दबाएँ।',
      aEn: 'On Home: (1) tap your issue icon (Tyre, Engine, Air Brake, Battery, Electrical, Diesel, Clutch, or Towing), (2) select truck size & highway side, (3) pick Standard or Emergency speed, and tap "Find Nearest Mechanic".',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'क्या लिखने की बजाय आवाज़ और फ़ोटो से समस्या बता सकते हैं?',
      qEn: 'Can I send a voice note and photo instead of typing?',
      aHi: 'बिल्कुल! होम स्क्रीन पर "आवाज़ बोलें" बटन दबाकर अपनी भाषा में समस्या रिकॉर्ड करें और "फ़ोटो लें" से ख़राब हिस्से की फ़ोटो जोड़ें।',
      aEn: 'Yes! Tap "Voice note" to speak your problem in your own language and tap "Add photo" to attach a clear picture of the breakdown.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'हाइवे की दिशा (किस साइड) चुनना क्यों ज़रूरी है?',
      qEn: 'Why is selecting the highway direction important?',
      aHi: 'डिवाइडर वाले हाइवे (जैसे NH-48) पर गलत साइड आने से मैकेनिक को यू-टर्न लेने में 15–30 मिनट लग सकते हैं। सही साइड चुनने से मैकेनिक सीधे आपके ट्रक तक तेज़ी से पहुँचता है।',
      aEn: 'On divided highways like NH-48, arriving on the wrong carriageway adds 15–30 minutes for a U-turn. Choosing the right side brings the mechanic straight to your truck.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'मैकेनिक खोजने का दायरा (Radius Waves) कैसे काम करता है?',
      qEn: 'How does the search radius wave dispatch work?',
      aHi: 'SOS भेजने पर पहले Wave 1 में 15 km के अंदर अलर्ट जाता है। अगर तुरंत कोई स्वीकार न करे तो Wave 2 में 35 km और Wave 3 में 60 km तक के वेरिफ़ाइड मैकेनिकों को अलर्ट भेजा जाता है।',
      aEn: 'Wave 1 alerts verified mechanics within 15 km. If unaccepted, Wave 2 expands to 35 km and Wave 3 expands up to 60 km automatically.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'अगर आसपास कोई मैकेनिक उपलब्ध न मिले तो क्या होगा?',
      qEn: 'What if no mechanic is found nearby?',
      aHi: 'यदि सभी वेव्स में कोई मैकेनिक उपलब्ध न हो, तो आप दोबारा प्रयास कर सकते हैं, WhatsApp सपोर्ट से मदद ले सकते हैं या तुरंत NHAI हेल्पलाइन 1033 पर कॉल कर सकते हैं।',
      aEn: 'If no mechanic accepts after all waves, you can retry the search, contact WhatsApp support, or dial the free NHAI 1033 highway helpline immediately.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'मैकेनिक आने में देर कर रहा है तो क्या करें?',
      qEn: 'What should I do if the assigned mechanic is delayed?',
      aHi: 'लाइव मैप पर दूरी और ETA देखें। सीधे Call या WhatsApp बटन से बात करें। 10 मिनट से ज़्यादा देरी या जवाब न मिलने पर Profile → Contact Us में जाकर कस्टमर केयर से संपर्क करें।',
      aEn: 'Check live distance and ETA on the map and use Call or WhatsApp. If there is no response or a long delay, reach out via Profile → Contact Us for reassignment.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.sos,
      qHi: 'क्या मैं SOS रिक्वेस्ट कैंसिल कर सकता हूँ?',
      qEn: 'Can I cancel my SOS request?',
      aHi: 'हाँ। Start OTP वेरिफ़ाई होने से पहले आप कभी भी बिना किसी चार्ज के रिक्वेस्ट कैंसिल कर सकते हैं।',
      aEn: 'Yes. You can cancel free of charge anytime before Start OTP arrival verification.',
    ),

    // --- OTP & Safety ---
    MarglyFaqItem(
      category: MarglyFaqCategory.otpSafety,
      qHi: 'Start OTP और End OTP क्या हैं और कब देने चाहिए?',
      qEn: 'What are Start OTP and End OTP and when do I share them?',
      aHi: 'दोनों 4-अंकों के सुरक्षा कोड हैं। Start OTP तभी दें जब मैकेनिक आपके ट्रक के पास पहुँच जाए। End OTP तभी दें जब काम पूरा हो जाए और आप संतुष्ट हों। फ़ोन पर पहले से कभी OTP न बताएँ।',
      aEn: 'Both are 4-digit safety codes. Share Start OTP only when the mechanic physically arrives at your truck. Share End OTP only after inspecting the completed repair. Never share OTPs over phone beforehand.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.otpSafety,
      qHi: 'लॉगिन OTP नहीं आ रहा या एक्सपायर हो गया तो क्या करें?',
      qEn: 'Login OTP did not arrive or expired — what should I do?',
      aHi: 'लॉगिन स्क्रीन पर OTP बॉक्स के नीचे 30-सेकंड का टाइमर चलता है। समय खत्म होने पर "OTP दोबारा भेजें (Resend OTP)" बटन दबाकर तुरंत नया कोड मँगाएँ।',
      aEn: 'A 30-second countdown timer runs under the 6 OTP boxes. Once expired, tap "Resend OTP" to request a fresh code immediately.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.otpSafety,
      qHi: 'क्या पैनिक SOS (Panic SOS) और NHAI 1033 अलग हैं?',
      qEn: 'What is the difference between Panic SOS and NHAI 1033?',
      aHi: 'Panic SOS सीधे Margly की सपोर्ट टीम को अलर्ट भेजता है। जीवन या दुर्घटना जैसी गंभीर आपात स्थिति में हमेशा पुलिस/एम्बुलेंस के लिए 112 या हाइवे रेस्क्यू के लिए NHAI 1033 पर तुरंत कॉल करें।',
      aEn: 'Panic SOS alerts the Margly Support War Room. For life-threatening emergencies, accidents, or crime, always call 112 (Emergency) or 1033 (NHAI Highway Helpline) immediately.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.otpSafety,
      qHi: 'मैं ट्रक मालिक या परिवार को लाइव लोकेशन कैसे भेजूं?',
      qEn: 'How can I share live repair status with the fleet owner or family?',
      aHi: 'मैकेनिक मिलने के बाद स्क्रीन पर "लाइव लिंक शेयर करें" दबाएँ। लिंक पर क्लिक करने वाला व्यक्ति केवल लाइव प्रगति और ETA देख सकता है — आपके OTP या निजी दस्तावेज़ सुरक्षित रहते हैं।',
      aEn: 'Tap "Share Live Link" on the active job screen. Anyone with the link sees only live job progress and ETA — never your OTPs or private KYC documents.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.otpSafety,
      qHi: 'रात में हाइवे पर ट्रक ख़राब होने पर क्या सावधानियाँ रखें?',
      qEn: 'What safety steps should I take during a night highway breakdown?',
      aHi: 'गाड़ी को सुरक्षित किनारे या सर्विस लेन पर रोकें, हैज़र्ड लाइट चालू करें, रिफ़्लेक्टिव ट्रायंगल लगाएँ, और लाइव ट्रैफ़िक लेन से दूर सुरक्षित स्थान पर खड़े रहें।',
      aEn: 'Pull onto the shoulder or service lane if possible, switch on hazard lights, place warning triangles, and stand safely away from live traffic lanes.',
    ),

    // --- Billing, Quotes & GST ---
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'बेस इंस्पेक्शन चार्ज कितना है?',
      qEn: 'What is the base inspection fee?',
      aHi: 'सामान्य बेस इंस्पेक्शन चार्ज ₹300 है (कॉरिडोर अनुसार बदल सकता है)। जब मैकेनिक Start OTP के साथ मौके पर पहुँचकर जाँच करता है, तो यह शुल्क देय होता है।',
      aEn: 'The standard base inspection fee is ₹300 (may vary by corridor). It is payable once the mechanic verifies Start OTP and inspects your vehicle on site.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'इमरजेंसी / रात का ₹299 चार्ज कब लगता है?',
      qEn: 'When is the ₹299 emergency / night surge charged?',
      aHi: 'यह शुल्क रात 10:00 PM से सुबह 6:00 AM (IST) के बीच या तेज़ प्रायोरिटी SOS चुनने पर लगता है। Margly फ़्लीट प्लान वाले ट्रकों पर यह हमेशा ₹0 होता है।',
      aEn: 'This applies between 22:00 and 06:00 IST or when priority SOS dispatch is requested. Active Margly Fleet Plan vehicles always pay ₹0 emergency surge.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'क्या बिना मेरी मंज़ूरी के मैकेनिक रिपेयर शुरू कर सकता है?',
      qEn: 'Can a mechanic start repairs without my quote approval?',
      aHi: 'नहीं। इंस्पेक्शन से ऊपर हर काम के लिए मैकेनिक पहले पार्ट्स और लेबर का अलग-अलग कोट भेजता है। आपकी (या फ़्लीट मालिक की) मंज़ूरी के बाद ही काम शुरू होता है।',
      aEn: 'No. Beyond basic inspection, the mechanic must submit an itemized quote separating parts and labour. Work proceeds only after explicit approval by you or the fleet owner.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'अगर मैं कोट देखकर रिपेयर मना कर दूँ तो कितना देना होगा?',
      qEn: 'What do I pay if I reject the repair quote on site?',
      aHi: 'यदि मैकेनिक Start OTP के बाद मौके पर पहुँच चुका है, तो रिपेयर मना करने पर केवल बेस इंस्पेक्शन चार्ज (और लागू होने पर इमरजेंसी चार्ज) देना होता है।',
      aEn: 'If the mechanic has already arrived and verified Start OTP, declining the repair quote means paying only the base inspection fee (plus any applicable emergency surge).',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'A4 PDF GST इनवॉइस कैसे डाउनलोड करें?',
      qEn: 'How do I download my A4 PDF GST invoice?',
      aHi: 'नीचे "हिस्ट्री" टैब खोलें → किसी भी बिल पर "View GST Invoice" दबाएँ → "A4 GST PDF डाउनलोड करें" बटन पर टैप करें। आप वहाँ से प्रिंट या शेयर भी कर सकते हैं।',
      aEn: 'Go to the History tab → tap "View GST Invoice" on any job → tap "Download A4 GST PDF". You can also print or share it directly.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'पेमेंट कट गया लेकिन स्टेटस अपडेट नहीं हुआ, क्या करें?',
      qEn: 'Online payment deducted but status is not updated?',
      aHi: '5 मिनट प्रतीक्षा करें और ऐप रीफ़्रेश करें। फिर भी अपडेट न हो तो Profile → Contact Us में उस जॉब को चुनकर चैट या कॉल करें — हमारी बिलिंग टीम तुरंत जाँच करेगी।',
      aEn: 'Wait 5 minutes and refresh the app. If it still shows pending, select the job inside Profile → Contact Us and chat or call our billing team.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.billing,
      qHi: 'रिफ़ंड कितने दिनों में मिलता है और विवाद की समय-सीमा क्या है?',
      qEn: 'How long do refunds take and what is the dispute window?',
      aHi: 'कैंसिलेशन के पात्र ऑनलाइन रिफ़ंड 5–7 कार्यदिवस में मूल खाते में आते हैं। बिल या रिपेयर विवाद काम पूरा होने के 48 घंटे के अंदर फ़ोटो/सबूत के साथ दर्ज किए जा सकते हैं।',
      aEn: 'Eligible cancellation refunds reach the original payment method within 5–7 business days. Quote or quality disputes can be raised within 48 hours of completion.',
    ),

    // --- Plans & Commission ---
    MarglyFaqItem(
      category: MarglyFaqCategory.plans,
      qHi: 'स्पेयर पार्ट्स पर कितना कमीशन लगता है?',
      qEn: 'What is Margly’s commission on spare parts?',
      aHi: 'स्पेयर पार्ट्स पर हमेशा 0% कमीशन लगता है — ड्राइवर या मैकेनिक दोनों से स्पेयर पार्ट्स पर कोई प्लेटफ़ॉर्म कमीशन नहीं लिया जाता।',
      aEn: '0% commission on spare parts — Margly never charges platform commission on spare parts for either drivers or mechanics.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.plans,
      qHi: 'Margly फ़्लीट प्लान (₹199/ट्रक/माह) के क्या फ़ायदे हैं?',
      qEn: 'What are the benefits of the Margly Fleet Plan (₹199/truck/mo)?',
      aHi: 'अनलिमिटेड ₹0 इमरजेंसी/रात SOS चार्ज, Wave-1 प्रायोरिटी डिस्पैच, फ़्लीट पोर्टल से मालिक द्वारा रिमोट कोट अप्रूवल, और कंसोलिडेटेड मासिक A4 GST बिलिंग।',
      aEn: 'Unlimited ₹0 emergency/night SOS surge, priority Wave-1 dispatch, remote quote approval from the Fleet Portal, and consolidated monthly A4 GST billing.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.plans,
      qHi: 'Margly Pro (मैकेनिक — ₹399/माह) से कितनी बचत होती है?',
      qEn: 'How much does Margly Pro (₹399/mo) save mechanics?',
      aHi: 'कमीशन सीधे आधा हो जाता है (लेबर + इंस्पेक्शन पर 10% से घटकर 5%), ड्राइवर ऐप पर Verified PRO बैज मिलता है, और अलर्ट दायरा 25 km से बढ़कर 45 km हो जाता है।',
      aEn: 'Commission drops in half (from 10% to 5% on labour + inspection), you receive a Verified PRO badge on the Driver app, and your priority dispatch radius expands from 25 km to 45 km.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.plans,
      qHi: 'सब्सक्रिप्शन प्लान कहाँ से खरीदें या बदलें?',
      qEn: 'Where do I purchase or change my subscription plan?',
      aHi: 'Profile टैब → "प्लान और बिलिंग" → "सब्सक्रिप्शन प्लान" में जाकर आप अपने ट्रक की संख्या चुन सकते हैं या Free से Pro/Fleet प्लान में अपग्रेड कर सकते हैं।',
      aEn: 'Go to Profile → Plan & Billing → Subscription plans to view pricing, calculate fleet truck counts, or switch between Free and Pro/Fleet plans.',
    ),

    // --- Partner & KYC ---
    MarglyFaqItem(
      category: MarglyFaqCategory.partner,
      qHi: 'मैकेनिक के रूप में जुड़ने के लिए कौन से दस्तावेज़ चाहिए?',
      qEn: 'What documents are required for Mechanic Partner KYC?',
      aHi: 'सक्रिय मोबाइल नंबर, गैराज/दुकान का नाम व लोकेशन, दुकान की फ़ोटो, और Masked Aadhaar/पहचान सत्यापन दस्तावेज़। सभी KYC फ़ाइलें प्राइवेट एन्क्रिप्टेड स्टोरेज में सुरक्षित रहती हैं।',
      aEn: 'Active mobile number, workshop name & location, garage photo, and masked Aadhaar / identity proof. All KYC files are stored inside private encrypted storage.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.partner,
      qHi: 'लॉक स्क्रीन पर नया SOS सायरन क्यों नहीं बज रहा है?',
      qEn: 'Why is the SOS siren not ringing when my phone is locked?',
      aHi: 'फ़ोन सेटिंग्स में Margly Partner की बैटरी "Unrestricted" करें, Alarm और Notification वॉल्यूम बढ़ाएँ, और Profile → Settings में "सायरन के साथ वाइब्रेशन" ऑन रखें।',
      aEn: 'Set Margly Partner battery to "Unrestricted", keep Alarm and Notification volumes up, and keep Siren Vibration enabled inside Profile → Settings.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.partner,
      qHi: 'कैश कमीशन बकाया ₹1,000 से ऊपर होने पर क्या होता है?',
      qEn: 'What happens if cash commission due exceeds ₹1,000?',
      aHi: 'नए SOS अलर्ट अस्थायी रूप से पॉज़ हो सकते हैं। Earnings टैब में "Pay UPI now" दबाकर बकाया जमा करते ही अलर्ट तुरंत चालू हो जाते हैं।',
      aEn: 'New SOS alerts may pause temporarily. Paying dues via "Pay UPI now" in the Earnings tab immediately reactivates alerts.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.partner,
      qHi: 'नए SOS अलर्ट को स्वीकार करने के लिए कितना समय मिलता है?',
      qEn: 'How long do I have to accept an incoming SOS alert?',
      aHi: '45 सेकंड का लाइव काउंटडाउन चलता है। समय खत्म होने पर रिक्वेस्ट अगले उपलब्ध मैकेनिक के पास चली जाती है।',
      aEn: 'You have 45 seconds to review distance, issue, and estimated payout before the request routes to the next nearby mechanic.',
    ),

    // --- Account & Privacy (DPDP) ---
    MarglyFaqItem(
      category: MarglyFaqCategory.privacy,
      qHi: 'क्या Margly मेरा फ़ोन नंबर या लोकेशन किसी को बेचता है?',
      qEn: 'Does Margly sell my phone number or location data?',
      aHi: 'कभी नहीं। आपका नंबर व लोकेशन केवल सक्रिय ब्रेकडाउन जॉब पूरा करने और सुरक्षा के लिए ही ज़रूरी मैकेनिक/फ़्लीट के साथ साझा होते हैं।',
      aEn: 'Never. Your phone number and location are shared strictly to complete active breakdown jobs and never sold to advertisers or brokers.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.privacy,
      qHi: 'DPDP Act, 2023 के तहत मुझे कौन से डेटा अधिकार मिलते हैं?',
      qEn: 'What data rights do I have under India’s DPDP Act, 2023?',
      aHi: 'Profile → "DPDP सहमति एवं डेटा अधिकार" में आप अपना डेटा सारांश देख सकते हैं, नाम सुधार सकते हैं, वैकल्पिक सहमति वापस ले सकते हैं, और खाता मिटाने का अनुरोध कर सकते हैं।',
      aEn: 'In Profile → DPDP Consent & Data Rights, you can view your data summary, correct your name, withdraw optional consents, and request account erasure.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.privacy,
      qHi: 'खाता डिलीट करने पर मेरा डेटा कब हटता है?',
      qEn: 'When is my data deleted after an erasure request?',
      aHi: 'आपका प्रोफ़ाइल और नॉन-स्टैच्युटरी मीडिया 30 दिनों के भीतर हटा दिया जाता है। केवल भारतीय टैक्स कानून के तहत ज़रूरी GST इनवॉइस और ऑडिट रिकॉर्ड कानूनी अवधि तक सुरक्षित रहते हैं।',
      aEn: 'Your profile and non-statutory media are purged within 30 days. Only GST tax invoices and audit logs mandated by Indian tax law are retained.',
    ),
    MarglyFaqItem(
      category: MarglyFaqCategory.privacy,
      qHi: 'शिकायत निवारण अधिकारी (Grievance Officer) से संपर्क कैसे करें?',
      qEn: 'How do I reach the Grievance Redressal Officer?',
      aHi: 'Profile → "गोपनीयता एवं कानून" → "शिकायत निवारण" खोलें। पावती का लक्ष्य 48 घंटे और समाधान का लक्ष्य 30 दिन है (DPDP Rules, 2025 की अधिकतम 90-दिन सीमा के भीतर)।',
      aEn: 'Open Profile → Privacy & Legal → Grievance officer. Target acknowledgement is 48 hours and resolution within 30 days (within the 90-day statutory cap under DPDP Rules, 2025).',
    ),
  ];
}

/// Searchable, categorized bilingual (Hindi & English) FAQ screen.
class MarglyFaqScreen extends StatefulWidget {
  final AppLanguage language;
  final bool isPartner;
  final VoidCallback? onOpenContact;

  const MarglyFaqScreen({
    super.key,
    required this.language,
    this.isPartner = false,
    this.onOpenContact,
  });

  @override
  State<MarglyFaqScreen> createState() => _MarglyFaqScreenState();
}

class _MarglyFaqScreenState extends State<MarglyFaqScreen> {
  final _searchCtrl = TextEditingController();
  MarglyFaqCategory _category = MarglyFaqCategory.all;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<MarglyFaqItem> get _filtered {
    final q = _query.trim().toLowerCase();
    return MarglyFaqCatalog.all.where((item) {
      if (_category != MarglyFaqCategory.all && item.category != _category) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.qHi.toLowerCase().contains(q) ||
          item.qEn.toLowerCase().contains(q) ||
          item.aHi.toLowerCase().contains(q) ||
          item.aEn.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isHi = widget.language == AppLanguage.hi;
    final accent =
        widget.isPartner ? MarglyColors.midnightSlate : MarglyColors.royalBlue;
    final items = _filtered;

    return Scaffold(
      backgroundColor: MarglyColors.pearlCanvas,
      appBar: AppBar(
        backgroundColor: accent,
        title: Text(
          isHi ? 'सामान्य सवाल (FAQs)' : 'Frequently Asked Questions',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
            children: [
              // Clean Live Search Input
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: isHi
                        ? 'कोई भी सवाल खोजें (जैसे OTP, बिल, कमीशन, सायरन...)'
                        : 'Search any question (OTP, GST bill, siren, KYC...)',
                    prefixIcon: const Icon(Icons.search_rounded, color: MarglyColors.textMuted),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    filled: false,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: MarglyColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: MarglyColors.border),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Horizontal Category Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: MarglyFaqCategory.values.map((cat) {
                    final selected = cat == _category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: MarglyPressScale(
                        pressedScale: 0.94,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _category = cat);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? accent : Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: selected ? accent : MarglyColors.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cat.icon,
                                  size: 14.5,
                                  color: selected ? Colors.white : MarglyColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isHi ? cat.labelHi : cat.labelEn,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected ? Colors.white : MarglyColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // Count Row
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  isHi
                      ? '${items.length} सवाल मिले'
                      : '${items.length} question${items.length == 1 ? '' : 's'} found',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: MarglyColors.textMuted,
                  ),
                ),
              ),

              if (items.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 36, color: MarglyColors.textMuted),
                      const SizedBox(height: 8),
                      Text(
                        isHi
                            ? 'इस खोज के लिए कोई सवाल नहीं मिला।'
                            : 'No matching questions found.',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: MarglyColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: items.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final f = entry.value;
                      return Column(
                        children: [
                          ExpansionTile(
                            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
                            shape: const Border(),
                            collapsedShape: const Border(),
                            leading: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Icon(f.category.icon, size: 16, color: accent),
                            ),
                            title: Text(
                              isHi ? f.qHi : f.qEn,
                              style: const TextStyle(
                                fontSize: 13.6,
                                fontWeight: FontWeight.w700,
                                color: MarglyColors.textPrimary,
                              ),
                            ),
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  isHi ? f.aHi : f.aEn,
                                  style: const TextStyle(
                                    fontSize: 13.2,
                                    color: MarglyColors.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (idx < items.length - 1)
                            const Divider(height: 1, indent: 60, color: Color(0xFFEDF0F5)),
                        ],
                      );
                    }).toList(),
                  ),
                ),

              const SizedBox(height: 20),

              // Still Need Help Footer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MarglyColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      isHi ? 'क्या आपका सवाल यहाँ नहीं मिला?' : 'Still have a question?',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: MarglyColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isHi
                          ? 'हमारी सपोर्ट टीम से सीधे चैट या कॉल पर बात करें।'
                          : 'Talk to our support team directly via chat or call.',
                      style: const TextStyle(fontSize: 12.2, color: MarglyColors.textMuted),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (widget.onOpenContact != null) ...[
                          Expanded(
                            child: MarglyPressScale(
                              pressedScale: 0.96,
                              child: ElevatedButton.icon(
                                onPressed: widget.onOpenContact,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accent,
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.support_agent_rounded, size: 18),
                                label: Text(isHi ? 'संपर्क करें' : 'Contact us'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: MarglyPressScale(
                            pressedScale: 0.96,
                            child: OutlinedButton.icon(
                              onPressed: () => ExternalLauncher.callNhaiHelpline(),
                              icon: const Icon(Icons.phone_in_talk_rounded, size: 18, color: MarglyColors.danger),
                              label: const Text(
                                'NHAI 1033',
                                style: TextStyle(color: MarglyColors.danger, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
