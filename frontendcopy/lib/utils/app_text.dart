import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

class AppText {

  // ✅ For UI usage (safe inside build)
  static String get(BuildContext context, String key) {
    final lang = context.watch<LanguageProvider>().currentLang;
    return _texts[key]?[lang] ?? _texts[key]?["en"] ?? key;
  }

  // 🔹 For async / SnackBar / navigation (non-reactive)
  static String getByContext(BuildContext context, String key) {
    final lang =
        Provider.of<LanguageProvider>(context, listen: false)
            .currentLang;

    return _texts[key]?[lang] ?? _texts[key]?["en"] ?? key;
  }

  static String getByLang(String lang, String key) {
    return _texts[key]?[lang] ?? _texts[key]?["en"] ?? key;
  }

  // 🔥 Your FULL TEXT MAP (Nothing Removed)
  static const Map<String, Map<String, String>> _texts = {

    // ===== GENERAL =====
    "smartpest": {
      "en": "SmartPest",
      "te": "స్మార్ట్‌పెస్ట్",
      "hi": "स्मार्टपेस्ट"
    },

    "hi_user": {
      "en": "Hi",
      "te": "హాయ్",
      "hi": "नमस्ते"
    },

    "welcome": {
      "en": "Welcome to SmartPest 🌿",
      "te": "స్మార్ట్‌పెస్ట్ కు స్వాగతం 🌿",
      "hi": "स्मार्टपेस्ट में आपका स्वागत है 🌿"
    },

    "tagline": {
      "en": "AI-powered Pest Detection & Pesticide Recommendation",
      "te": "AI ఆధారిత పురుగు గుర్తింపు & పురుగుమందు సూచనలు",
      "hi": "AI आधारित कीट पहचान और कीटनाशक सुझाव"
    },

    // ===== HOME STEPS =====
    "step1": {
      "en": "Upload a clear image of the pest.",
      "te": "పురుగును స్పష్టంగా ఉన్న చిత్రాన్ని అప్లోడ్ చేయండి.",
      "hi": "कीट की साफ तस्वीर अपलोड करें।"
    },

    "step2": {
      "en": "AI will identify the pest.",
      "te": "AI పురుగును గుర్తిస్తుంది.",
      "hi": "AI कीट की पहचान करेगा।"
    },

    "step3": {
      "en": "Get pesticide suggestions with dosage.",
      "te": "మోతాదుతో పురుగుమందు సూచనలు పొందండి.",
      "hi": "खुराक के साथ कीटनाशक सुझाव प्राप्त करें।"
    },

    "step4": {
      "en": "Follow all safety precautions.",
      "te": "అన్ని భద్రతా సూచనలు పాటించండి.",
      "hi": "सभी सुरक्षा सावधानियों का पालन करें।"
    },

    // ===== LEADERBOARD =====
    "frequent_pests": {
      "en": "🔥 Frequently Detected Pests",
      "te": "🔥 తరచుగా గుర్తించిన పురుగులు",
      "hi": "🔥 सबसे अधिक पहचाने गए कीट"
    },

    "fetching_rankings": {
      "en": "Fetching rankings...",
      "te": "ర్యాంకులు తీసుకుంటున్నాం...",
      "hi": "रैंकिंग प्राप्त की जा रही है..."
    },

    "no_detections": {
      "en": "No detections recorded globally yet.",
      "te": "ప్రపంచవ్యాప్తంగా ఇంకా గుర్తింపులు లేవు.",
      "hi": "अभी तक कोई वैश्विक पहचान दर्ज नहीं हुई है।"
    },

    "view_leaderboard": {
      "en": "View Full Leaderboard",
      "te": "పూర్తి లీడర్‌బోర్డ్ చూడండి",
      "hi": "पूरा लीडरबोर्ड देखें"
    },

    "times": {
      "en": "times",
      "te": "సార్లు",
      "hi": "बार"
    },

    // ===== DETECTION PAGE =====
    "pest_detection": {
      "en": "Pest Detection",
      "te": "పురుగు గుర్తింపు",
      "hi": "कीट पहचान"
    },

    "instruction_block": {
      "en": "Upload or capture an image of the pest for detection.\n\n📷 Upload: Select a pest image from your gallery.\n🤳 Capture: Use your camera to take a clear picture.\n\n✔ Ensure pest is clearly visible & in focus.\n✔ Good lighting improves detection.\n✔ Only one pest should be in focus for accuracy.",
      "te": "గుర్తింపుకోసం పురుగు చిత్రాన్ని అప్లోడ్ చేయండి లేదా తీసుకోండి.\n\n📷 అప్లోడ్: గ్యాలరీ నుండి చిత్రాన్ని ఎంచుకోండి.\n🤳 క్యాప్చర్: స్పష్టమైన ఫోటో తీసుకోండి.\n\n✔ పురుగు స్పష్టంగా కనిపించాలి.\n✔ మంచి వెలుతురు అవసరం.\n✔ ఒకేసారి ఒక పురుగు మాత్రమే ఫోకస్‌లో ఉండాలి.",
      "hi": "पहचान के लिए कीट की तस्वीर अपलोड या कैप्चर करें।\n\n📷 अपलोड: गैलरी से तस्वीर चुनें।\n🤳 कैप्चर: स्पष्ट फोटो लें।\n\n✔ कीट स्पष्ट दिखना चाहिए।\n✔ अच्छी रोशनी होनी चाहिए।\n✔ एक समय में केवल एक कीट फोकस में हो।"
    },

    "upload_image": {
      "en": "Upload Image",
      "te": "చిత్రం అప్లోడ్ చేయండి",
      "hi": "चित्र अपलोड करें"
    },

    "capture_image": {
      "en": "Capture Image",
      "te": "ఫోటో తీసుకోండి",
      "hi": "फोटो खींचें"
    },

    "retake": {
      "en": "Retake",
      "te": "మళ్లీ తీసుకోండి",
      "hi": "दोबारा लें"
    },

    "upload": {
      "en": "Upload",
      "te": "అప్లోడ్ చేయండి",
      "hi": "अपलोड करें"
    },

    "detected_pest": {
      "en": "Detected Pest",
      "te": "గుర్తించిన పురుగు",
      "hi": "पहचाना गया कीट"
    },

    "upload_failed": {
      "en": "Upload failed",
      "te": "అప్లోడ్ విఫలమైంది",
      "hi": "अपलोड विफल"
    },

    "failed_send": {
      "en": "Failed to send image",
      "te": "చిత్రం పంపడం విఫలమైంది",
      "hi": "चित्र भेजना विफल"
    },

    "get_started": {
      "en": "Get Started",
      "te": "ప్రారంభించండి",
      "hi": "शुरू करें"
    },

    // ===== RESULT PAGE =====
    "pest_information": {
      "en": "Pest Information",
      "te": "పురుగు సమాచారం",
      "hi": "कीट जानकारी"
    },

    "no_pest_detected": {
      "en": "No Pest Detected",
      "te": "పురుగు గుర్తించబడలేదు",
      "hi": "कोई कीट नहीं मिला"
    },

    "try_clear_image": {
      "en": "Try uploading a clear pest image.",
      "te": "స్పష్టమైన పురుగు చిత్రాన్ని అప్లోడ్ చేయండి.",
      "hi": "स्पष्ट कीट तस्वीर अपलोड करें।"
    },

    "description": {
      "en": "Description",
      "te": "వివరణ",
      "hi": "विवरण"
    },

    "recommended_pesticides": {
      "en": "Recommended Pesticides",
      "te": "సూచించిన పురుగుమందులు",
      "hi": "अनुशंसित कीटनाशक"
    },

    "no_description": {
      "en": "No description available.",
      "te": "వివరణ అందుబాటులో లేదు.",
      "hi": "कोई विवरण उपलब्ध नहीं।"
    },

    "no_pesticide_info": {
      "en": "No pesticide information found.",
      "te": "పురుగుమందు సమాచారం అందుబాటులో లేదు.",
      "hi": "कीटनाशक जानकारी उपलब्ध नहीं।"
    },

    "no_chemical_control": {
      "en": "No chemical control available.",
      "te": "రసాయన నియంత్రణ అందుబాటులో లేదు.",
      "hi": "कोई रासायनिक नियंत्रण उपलब्ध नहीं।"
    },

    "name": {
      "en": "Name",
      "te": "పేరు",
      "hi": "नाम"
    },

    "dosage": {
      "en": "Dosage",
      "te": "మోతాదు",
      "hi": "खुराक"
    },

    "precautions": {
      "en": "Precautions",
      "te": "జాగ్రత్తలు",
      "hi": "सावधानियाँ"
    },

    "download_pdf": {
      "en": "Download PDF",
      "te": "PDF డౌన్‌లోడ్ చేయండి",
      "hi": "PDF डाउनलोड करें"
    },

    "detection_report": {
      "en": "SmartPest Detection Report",
      "te": "స్మార్ట్‌పెస్ట్ గుర్తింపు నివేదిక",
      "hi": "स्मार्टपेस्ट पहचान रिपोर्ट"
    },

    "generated_by": {
      "en": "Generated by SmartPest AI Assistant",
      "te": "స్మార్ట్‌పెస్ట్ AI సహాయకుడు రూపొందించినది",
      "hi": "स्मार्टपेस्ट AI द्वारा जनरेट किया गया"
    },

    "pest_name_label": {
      "en": "Pest Name:",
      "te": "పురుగు పేరు:",
      "hi": "कीट नाम:"
    },

    // ===== RESULT PAGE SECTIONS =====
    "scientific_name": {
      "en": "Scientific Name",
      "te": "శాస్త్రీయ పేరు",
      "hi": "वैज्ञानिक नाम"
    },

    "life_cycle": {
      "en": "Life Cycle",
      "te": "జీవన చక్రం",
      "hi": "जीवन चक्र"
    },

    "affected_crops": {
      "en": "Affected Crops",
      "te": "ప్రభావిత పంటలు",
      "hi": "प्रभावित फसलें"
    },

    "symptoms": {
      "en": "Symptoms",
      "te": "లక్షణాలు",
      "hi": "लक्षण"
    },

    "economic_importance": {
      "en": "Economic Importance",
      "te": "ఆర్థిక ప్రాముఖ్యత",
      "hi": "आर्थिक महत्व"
    },

    "cultural_control": {
      "en": "Cultural Control",
      "te": "సాంస్కృతిక నియంత్రణ",
      "hi": "सांस्कृतिक नियंत्रण"
    },

    "biological_control": {
      "en": "Biological Control",
      "te": "జీవ నియంత్రణ",
      "hi": "जैविक नियंत्रण"
    },

    "chemical_control": {
      "en": "Chemical Control",
      "te": "రసాయన నియంత్రణ",
      "hi": "रासायनिक नियंत्रण"
    },

    "mode_of_action": {
      "en": "Mode of Action",
      "te": "చర్య విధానం",
      "hi": "कार्य करने का तरीका"
    },
  };
}