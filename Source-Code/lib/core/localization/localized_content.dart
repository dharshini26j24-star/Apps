import '../../features/learning/data/learning_modules_data.dart';
import '../../features/quizzes/data/quiz_bank.dart';
import 'app_localizations.dart';

/// Tamil translations for all 3 learning modules, all 9 lessons,
/// and all quiz packs, questions, options, and explanations.
abstract final class LocalizedContent {
  // --- Learning Modules & Lessons (Tamil) ---
  static const Map<String, Map<String, String>> _moduleTa =
      <String, Map<String, String>>{
    'mod_beginner': <String, String>{
      'title': 'ஆரம்ப நிலை — உரிமம் & பதிப்புரிமை அடிப்படைகள்',
      'subtitle':
          'தானியங்கி பதிப்புரிமை, கிரியேட்டிவ் காமன்ஸ் குறியீடுகள் மற்றும் பொது கள அடிப்படைகளை இங்கே தொடங்குங்கள்.',
    },
    'mod_intermediate': <String, String>{
      'title': 'இடைநிலை — ஆதாரக் குறிப்பு, மாற்றங்கள் & வணிக விதிகள்',
      'subtitle':
          'TASL ஆதாரக் குறிப்பு, வணிகமற்ற எல்லைகள் மற்றும் பாதுகாப்பான மாற்றங்களை கற்றுக்கொள்ளுங்கள்.',
    },
    'mod_advanced': <String, String>{
      'title': 'மேம்பட்ட நிலை — மென்பொருள் உரிமங்கள், உரிமை & தணிக்கை',
      'subtitle':
          'திறந்த மூல மென்பொருள் இணக்கம், ஒப்பந்த IP உரிமை மற்றும் சட்ட தணிக்கை தயார்நிலையை அறிந்து கொள்ளுங்கள்.',
    },
  };

  static const Map<String, Map<String, dynamic>> _lessonTa =
      <String, Map<String, dynamic>>{
    'les_beg_1': <String, dynamic>{
      'title': 'பதிப்புரிமை உங்கள் படைப்பை எவ்வாறு தானாகப் பாதுகாக்கிறது',
      'summary':
          'பதிப்புரிமை எப்போது தொடங்குகிறது, எந்த படைப்புகள் பாதுகாக்கப்படுகின்றன என்பதை எளிதாக அறிந்து கொள்ளுங்கள்.',
      'keyPoints': <String>[
        'அசல் படைப்பு உருவாக்கப்பட்ட உடனேயே பதிப்புரிமை தானாகவே தொடங்குகிறது.',
        'எழுத்து, புகைப்படம், இசை, குறியீடு போன்ற வெளிப்பாடுகள் பாதுகாக்கப்படுகின்றன.',
        'பிறரின் படைப்பை மீண்டும் வெளியிட அனுமதி அல்லது உரிமம் அவசியம்.',
      ],
      'exampleTitle': 'உதாரணம்: அசல் செயலி திரைகள் & கட்டுரைகள்',
      'example':
          'ஒரு மாணவர் எழுதும் பாடக் குறிப்புகள் மற்றும் வரைபடங்கள் பதிவு இல்லாமலேயே பதிப்புரிமையால் பாதுகாக்கப்படுகின்றன.',
    },
    'les_beg_2': <String, dynamic>{
      'title': 'கிரியேட்டிவ் காமன்ஸ் குறியீடுகள் (BY, SA, NC, ND)',
      'summary':
          'நான்கு முக்கிய கிரியேட்டிவ் காமன்ஸ் நிபந்தனைகளை ஒரே பார்வையில் புரிந்து கொள்ளுங்கள்.',
      'keyPoints': <String>[
        'BY (ஆதாரக் குறிப்பு): படைப்பாளருக்கு கட்டாயம் நன்றி தெரிவிக்க வேண்டும்.',
        'SA (அதே உரிமம்): மாற்றப்பட்ட படைப்பை அதே உரிமத்தில் பகிர வேண்டும்.',
        'NC (வணிகமற்றது): வணிக லாபத்திற்காக பயன்படுத்தக் கூடாது.',
        'ND (மாற்றமில்லை): மூலப் படைப்பை மாற்றாமல் மட்டுமே பகிர வேண்டும்.',
      ],
      'exampleTitle': 'உதாரணம்: வகுப்பறை பயிற்சி ஸ்லைடுகள்',
      'example':
          'CC BY-NC 4.0 ஸ்லைடுகளை இலவச பல்கலைக்கழக பயிற்சிக்காக மொழிபெயர்த்து நன்றி குறிப்பிட்டு பயன்படுத்தலாம்.',
    },
    'les_beg_3': <String, dynamic>{
      'title': 'பொது களம் (Public Domain) & CC0 பாதுகாப்பு அடிப்படைகள்',
      'summary':
          'எந்தப் படைப்புகள் பொது களத்தில் உள்ளன மற்றும் CC0 எவ்வாறு செயல்படுகிறது என்பதை அறிக.',
      'keyPoints': <String>[
        'பொது களப் படைப்புகளுக்கு பதிப்புரிமை கட்டுப்பாடுகள் இல்லை.',
        'CC0 மூலம் படைப்பாளர்கள் உலகளாவிய உரிமைகளை விட்டுக்கொடுக்கலாம்.',
        'இலவச இணையதளங்களில் உள்ள படங்களின் மூல உரிமத்தை எப்போதும் சரிபாருங்கள்.',
      ],
      'exampleTitle': 'உதாரணம்: NASA படங்களை செயலியில் பயன்படுத்துதல்',
      'example':
          'வணிக வானியல் செயலியில் NASA பொது கள விண்வெளிப் படங்களை கட்டணமின்றி பயன்படுத்தலாம்.',
    },
    'les_int_1': <String, dynamic>{
      'title': 'அனைத்து ஊடகங்களிலும் TASL ஆதாரக் குறிப்பு',
      'summary':
          'வலைப்பதிவுகள், வீடியோக்கள், பாட்காஸ்ட்கள் மற்றும் ஆய்வுக் கட்டுரைகளுக்கான சரியான ஆதாரக் குறிப்பு எழுதுவது எப்படி.',
      'keyPoints': <String>[
        'TASL என்பது தலைப்பு, ஆசிரியர், மூல இணைப்பு மற்றும் உரிம இணைப்பு.',
        'படத்தை வெட்டினாலோ மொழிபெயர்த்தாலோ மாற்றத்தைக் குறிப்பிட வேண்டும்.',
        'ஆதாரக் குறிப்பை படைப்பிற்கு அருகில் அல்லது விளக்கப் பகுதியில் இட வேண்டும்.',
      ],
      'exampleTitle': 'உதாரணம்: இணையதளத்தில் வெட்டப்பட்ட புகைப்படம்',
      'example':
          'ஆதாரக் குறிப்பில் தலைப்பு, புகைப்படக்காரர் பெயர், இணைப்பு, CC BY 4.0 மற்றும் 16:9 அளவில் வெட்டப்பட்டது என குறிப்பிட வேண்டும்.',
    },
    'les_int_2': <String, dynamic>{
      'title': 'வணிகம் மற்றும் வணிகமற்ற (NC) எல்லைகள்',
      'summary':
          'விளம்பரங்கள், கட்டண செயலிகள் மற்றும் இலாப நோக்கமற்ற நிகழ்வுகளில் NC விதிகளை மதிப்பிடுங்கள்.',
      'keyPoints': <String>[
        'NC என்பது பயன்பாட்டின் தன்மையைப் பொறுத்தது, பயனரின் வகையை மட்டும் அல்ல.',
        'விளம்பர வருமானம் உள்ள செயலிகள் பொதுவாக வணிகப் பயன்பாடாகக் கருதப்படும்.',
        'சந்தேகம் இருந்தால் CC BY / CC0 தேர்வு செய்யவும் அல்லது எழுத்துப்பூர்வ அனுமதி பெறவும்.',
      ],
      'exampleTitle': 'உதாரணம்: விளம்பர வருமானம் கொண்ட வலைப்பதிவு',
      'example':
          'விளம்பரங்கள் உள்ள வலைப்பதிவில் CC BY-NC படத்திற்கு பதிலாக CC BY 4.0 படத்தை பயன்படுத்துவது பாதுகாப்பானது.',
    },
    'les_int_3': <String, dynamic>{
      'title': 'ShareAlike (SA) & NoDerivatives (ND) விதிகளுடன் மாற்றங்கள்',
      'summary':
          'எப்போது மாற்றம் புதிய படைப்பாக மாறுகிறது மற்றும் SA / ND எவ்வாறு கட்டுப்படுத்துகின்றன என்பதை அறிக.',
      'keyPoints': <String>[
        'மொழிபெயர்ப்புகள் மற்றும் பெரிய திருத்தங்கள் வழித்தோன்றல் படைப்புகளாகும்.',
        'CC BY-SA கீழ் மாற்றப்பட்ட படைப்பும் அதே CC BY-SA உரிமத்தில் பகிரப்பட வேண்டும்.',
        'CC BY-ND கீழ் மாற்றப்பட்ட பதிப்புகளை பொதுவில் பகிர அனுமதி இல்லை.',
      ],
      'exampleTitle': 'உதாரணம்: திறந்த கையேட்டை மொழிபெயர்த்தல்',
      'example':
          'CC BY-SA 4.0 கையேட்டை தமிழில் மொழிபெயர்த்தால், தமிழ் பதிப்பும் CC BY-SA 4.0 உரிமத்திலேயே வெளியிடப்பட வேண்டும்.',
    },
    'les_adv_1': <String, dynamic>{
      'title': 'திறந்த மூல மென்பொருள் vs கிரியேட்டிவ் காமன்ஸ் இணக்கம்',
      'summary':
          'மென்பொருள் குறியீட்டிற்கு MIT, Apache 2.0, GPL ஏன் பரிந்துரைக்கப்படுகின்றன என்பதை அறிக.',
      'keyPoints': <String>[
        'மென்பொருள் குறியீட்டிற்கு CC உரிமங்களுக்கு பதிலாக MIT/Apache/GPL பயன்படுத்த வேண்டும்.',
        'MIT/Apache உரிமங்கள் வணிக செயலிகளில் பதிப்புரிமை அறிவிப்புடன் அனுமதிக்கின்றன.',
        'GPL உரிமம் மாற்றப்பட்ட மூலக் குறியீட்டை அதே GPL கீழ் பகிர வேண்டும்.',
      ],
      'exampleTitle': 'உதாரணம்: Flutter APK & Web Portal வெளியீடு',
      'example':
          'MIT/BSD Flutter தொகுப்புகளின் உரிம அறிவிப்புகளை வெளியீட்டு தொகுப்பில் சேர்த்து பாதுகாப்பாக வெளியிடலாம்.',
    },
    'les_adv_2': <String, dynamic>{
      'title': 'உரிமை, பணி ஒப்பந்தம் & ஃப்ரீலான்ஸர் IP ஒப்பந்தங்கள்',
      'summary':
          'நிறுவனர்கள், ஊழியர்கள் மற்றும் ஃப்ரீலான்ஸர்கள் இடையேயான உரிமை முரண்பாடுகளைத் தவிர்க்கவும்.',
      'keyPoints': <String>[
        'பணி நேரத்தில் ஊழியர்கள் உருவாக்கும் படைப்புகள் பொதுவாக நிறுவனத்திற்குச் சொந்தமானவை.',
        'எழுத்துப்பூர்வ ஒப்பந்தம் இல்லாவிட்டால் ஃப்ரீலான்ஸரே பதிப்புரிமை வைத்திருப்பார்.',
        'மூன்றாம் தரப்பு எழுத்துரு, ஐகான் உரிமங்களை தனியாகப் பதிவு செய்ய வேண்டும்.',
      ],
      'exampleTitle': 'உதாரணம்: பிராண்ட் சின்னம் வடிவமைத்தல்',
      'example':
          'ஃப்ரீலான்ஸ் வடிவமைப்பாளருடன் எழுத்துப்பூர்வ IP உரிமை மாற்ற ஒப்பந்தம் கையெழுத்திடுவது அவசியம்.',
    },
    'les_adv_3': <String, dynamic>{
      'title': 'சட்ட இணக்கத் தணிக்கை & உரிமப் பதிவுப் பராமரிப்பு',
      'summary':
          'ஒவ்வொரு செயலி வெளியீட்டிற்கு முன்பும் சரிபார்க்கக்கூடிய உரிமப் பதிவேட்டை உருவாக்குங்கள்.',
      'keyPoints': <String>[
        'அனைத்து மூன்றாம் தரப்பு படங்கள், மூல இணைப்புகள் மற்றும் உரிமங்களைப் பட்டியலிடுங்கள்.',
        'எழுத்துப்பூர்வ அனுமதி மின்னஞ்சல்களை பாதுகாப்பாக சேமித்து வையுங்கள்.',
        'வெளியீட்டிற்கு முன்பு அனைத்து ஆதாரக் குறிப்புகளையும் தணிக்கை செய்யுங்கள்.',
      ],
      'exampleTitle': 'உதாரணம்: v1.0 வெளியீட்டிற்கு முந்தைய தணிக்கை',
      'example':
          'வெளியீட்டிற்கு முன்பு அனைத்து புகைப்படம் மற்றும் தொகுப்புகளின் உரிம ஆதாரங்களை குழு சரிபார்க்கிறது.',
    },
  };

  // --- Quiz Packs & Questions (Tamil) ---
  static const Map<String, Map<String, String>> _quizPackTa =
      <String, Map<String, String>>{
    'quiz_cc_mastery': <String, String>{
      'title': 'கிரியேட்டிவ் காமன்ஸ் & ஆதாரக் குறிப்பு தேர்ச்சி',
      'description':
          'பல தேர்வு, சரி/தவறு மற்றும் சூழ்நிலை கேள்விகள் மூலம் CC உரிமங்கள் மற்றும் TASL அறிவை சோதிக்கவும்.',
    },
    'quiz_commercial_remixes': <String, String>{
      'title': 'வணிக பயன்பாடு, மாற்றங்கள் & கட்டுப்பாடுகள்',
      'description':
          'NC, ND மற்றும் SA விதிகளை நடைமுறை சூழ்நிலைகளில் பயிற்சி செய்யுங்கள்.',
    },
    'quiz_enterprise_compliance': <String, String>{
      'title': 'உரிமை, திறந்த மூல & தணிக்கை சூழ்நிலைகள்',
      'description':
          'ஃப்ரீலான்ஸர் IP உரிமை, MIT/GPL மென்பொருள் உரிமங்கள் மற்றும் தணிக்கை கேள்விகள்.',
    },
    'practice_mcq': <String, String>{
      'title': 'பல தேர்வு பயிற்சி வினாடி வினா',
      'description': 'LICENSIA முழுவதும் உள்ள பல தேர்வு கேள்விகள்.',
    },
    'practice_tf': <String, String>{
      'title': 'சரி / தவறு பயிற்சி வினாடி வினா',
      'description': 'விரைவான சரி அல்லது தவறு உரிம சோதனைகள்.',
    },
    'practice_scenario': <String, String>{
      'title': 'சூழ்நிலை அடிப்படையிலான பயிற்சி',
      'description': 'நடைமுறை உரிமம் மற்றும் சட்ட இணக்க வழக்குகள்.',
    },
    'recommended_practice': <String, String>{
      'title': 'தனிப்பயனாக்கப்பட்ட பயிற்சி வினாடி வினா',
      'description': 'உங்கள் தவறான விடைகள் மற்றும் கற்றல் திட்டத்தின் அடிப்படையில் தேர்ந்தெடுக்கப்பட்ட கேள்விகள்.',
    },
  };

  static const Map<String, Map<String, dynamic>> _questionTa =
      <String, Map<String, dynamic>>{
    'q_cc_1': <String, dynamic>{
      'prompt': 'TASL ஆதாரக் குறிப்பு தரநிலையில் உள்ள நான்கு கூறுகள் யாவை?',
      'options': <String>[
        'தலைப்பு, ஆசிரியர், ஆதாரம், உரிமம்',
        'தலைப்பு, நிறுவனம், முத்திரை, சட்டம்',
        'நேரம், பகுதி, அளவு, இணைப்பு',
        'வகை, கணக்கு, பகிர்வு, பதிவு',
      ],
      'explanation':
          'TASL என்பது Title (தலைப்பு), Author (ஆசிரியர்), Source (ஆதார இணைப்பு), License (உரிம இணைப்பு) ஆகிய நான்கைக் குறிக்கும்.',
    },
    'q_cc_2': <String, dynamic>{
      'prompt':
          'சரி அல்லது தவறு: Google Images-இல் பொதுவில் தெரியும் அனைத்து படங்களும் தானாகவே பொது களத்தில் (Public Domain) உள்ளன.',
      'options': <String>['சரி', 'தவறு'],
      'explanation':
          'தவறு. இணையத்தில் தெரியும் படங்கள் பொது களமாக (CC0) அறிவிக்கப்படாதவரை பதிப்புரிமையால் பாதுகாக்கப்படுகின்றன.',
    },
    'q_cc_3': <String, dynamic>{
      'scenario':
          'சூழ்நிலை: CC BY 4.0 உரிமம் கொண்ட ஒரு விளக்கப்படத்தை பதிவிறக்கம் செய்து, உங்கள் வணிக வலைப்பதிவு தலைப்பிற்கு ஏற்ப வெட்டுகிறீர்கள்.',
      'prompt': 'CC BY 4.0 விதிக்கு இணங்க நீங்கள் என்ன செய்ய வேண்டும்?',
      'options': <String>[
        'எதுவும் தேவையில்லை, வெட்டியதால் அது புதிய படைப்பு.',
        'முழு TASL ஆதாரக் குறிப்பு மற்றும் படம் வெட்டப்பட்டதைக் குறிப்பிட வேண்டும்.',
        'கட்டாய வணிகக் கட்டணம் செலுத்த வேண்டும்.',
        'உங்கள் முழு இணையதளத்தையும் CC BY 4.0 கீழ் வெளியிட வேண்டும்.',
      ],
      'explanation':
          'CC BY 4.0 வணிகப் பயன்பாடு மற்றும் வெட்டுதல் போன்ற மாற்றங்களை அனுமதிக்கிறது; ஆனால் முழு TASL குறிப்பு மற்றும் மாற்ற விவரம் அவசியம்.',
    },
    'q_cr_1': <String, dynamic>{
      'prompt':
          'படைப்பை மாற்றாமல் மட்டுமே வணிக ரீதியாகப் பகிர அனுமதிக்கும் CC உரிமம் எது?',
      'options': <String>['CC BY-NC', 'CC BY-ND', 'CC BY-SA', 'CC BY-NC-ND'],
      'explanation':
          'CC BY-ND வணிகப் பகிர்வை அனுமதிக்கிறது, ஆனால் மாற்றப்பட்ட பதிப்புகளை பகிர்வதை தடை செய்கிறது.',
    },
    'q_cr_2': <String, dynamic>{
      'prompt':
          'சரி அல்லது தவறு: CC BY-SA 4.0 பாடப்புத்தகத்தை வேறொரு மொழியில் மொழிபெயர்த்தால், அந்த மொழிபெயர்ப்பையும் CC BY-SA 4.0 உரிமத்திலேயே பகிர வேண்டும்.',
      'options': <String>['சரி', 'தவறு'],
      'explanation':
          'சரி. மொழிபெயர்ப்பு ஒரு மாற்றமாகும்; எனவே ShareAlike (SA) நிபந்தனைப்படி அதே உரிமத்தில் பகிர வேண்டும்.',
    },
    'q_cr_3': <String, dynamic>{
      'scenario':
          'சூழ்நிலை: ஒரு விளையாட்டு நிறுவனம் விளம்பர வருமானம் உள்ள இலவச செயலியில் CC BY-NC 4.0 இசையைப் பயன்படுத்த விரும்புகிறது.',
      'prompt': 'CC BY-NC 4.0 கீழ் இந்த பயன்பாடு அனுமதிக்கப்படுகிறதா?',
      'options': <String>[
        'ஆம், செயலி பதிவிறக்க இலவசம்.',
        'ஆம், இசையமைப்பாளருக்கு நன்றி குறிப்பிட்டால் போதும்.',
        'இல்லை, விளம்பர வருமானம் உள்ள செயலிகள் வணிகப் பயன்பாடாகும்; NC விதியை மீறும்.',
        'ஆம், 30 வினாடிகளுக்கு குறைவாக பயன்படுத்தினால் போதும்.',
      ],
      'explanation':
          'NonCommercial (NC) நிபந்தனை விளம்பர வருமானம் போன்ற வணிகப் பயன்பாடுகளை தடை செய்கிறது.',
    },
    'q_cr_4': <String, dynamic>{
      'scenario':
          'சூழ்நிலை: ஒரு தன்னார்வ நிறுவனம் CC BY-NC-ND 4.0 சுவரொட்டியில் தனது சின்னத்தை (Logo) சேர்த்து Instagram-இல் பகிர விரும்புகிறது.',
      'prompt': 'சின்னத்தைச் சேர்ப்பது எந்தக் கட்டுப்பாட்டை மீறுகிறது?',
      'options': <String>[
        'NoDerivatives (ND) — படைப்பை மாற்றாமல் மட்டுமே பகிர வேண்டும்.',
        'Attribution (BY) — சமூக வலைதளத்தில் சின்னம் கூடாது.',
        'ShareAlike (SA) — Instagram இதை அனுமதிக்காது.',
        'எதுவும் இல்லை — தன்னார்வ நிறுவனங்களுக்கு விலக்கு உண்டு.',
      ],
      'explanation':
          'படத்தில் சின்னம் சேர்ப்பது அதை மாற்றுவதாகக் கருதப்படும்; ND உரிமத்தில் மாற்றப்பட்ட படங்களைப் பகிரக் கூடாது.',
    },
    'q_ec_1': <String, dynamic>{
      'prompt':
          'சரி அல்லது தவறு: எழுத்துப்பூர்வ IP ஒப்பந்தம் இல்லாவிட்டாலும் ஃப்ரீலான்ஸருக்கு கட்டணம் செலுத்தினால் பதிப்புரிமை தானாகவே வாடிக்கையாளருக்கு மாறிவிடும்.',
      'options': <String>['சரி', 'தவறு'],
      'explanation':
          'தவறு. எழுத்துப்பூர்வ உரிமை மாற்ற ஒப்பந்தம் இல்லாமல் ஃப்ரீலான்ஸரே பதிப்புரிமை வைத்திருப்பார்.',
    },
    'q_ec_2': <String, dynamic>{
      'prompt':
          'மென்பொருள் மூலக் குறியீட்டிற்கு கிரியேட்டிவ் காமன்ஸ் எதைப் பரிந்துரைக்கிறது?',
      'options': <String>[
        'MIT, Apache 2.0 அல்லது GPL போன்ற திறந்த மூல மென்பொருள் உரிமங்கள்',
        'CC BY-NC-ND 4.0',
        'வாய்மொழி அனுமதி மட்டும்',
        'மென்பொருளுக்கு உரிமம் தேவையில்லை',
      ],
      'explanation':
          'மென்பொருள் குறியீட்டிற்கு MIT, Apache 2.0, GPL போன்ற மென்பொருள் உரிமங்களையே Creative Commons பரிந்துரைக்கிறது.',
    },
    'q_ec_3': <String, dynamic>{
      'scenario':
          'சூழ்நிலை: உங்கள் குழு MIT உரிமம் கொண்ட Flutter தொகுப்பை வணிக Android APK மற்றும் Web செயலியில் பயன்படுத்துகிறது.',
      'prompt': 'MIT உரிமத்தின் முக்கிய சட்டக் கடமை என்ன?',
      'options': <String>[
        'உங்கள் முழு வணிக செயலியையும் திறந்த மூலமாக வெளியிட வேண்டும்.',
        'அசல் பதிப்புரிமை மற்றும் MIT உரிம அறிவிப்பை வெளியீட்டில் பாதுகாக்க வேண்டும்.',
        'ஒவ்வொரு பயனருக்கும் வருடாந்திர கட்டணம் செலுத்த வேண்டும்.',
        'அனைத்து ஆசிரியர் குறிப்புகளையும் நீக்க வேண்டும்.',
      ],
      'explanation':
          'MIT உரிமம் வணிகப் பயன்பாட்டை அனுமதிக்கிறது; அசல் பதிப்புரிமை மற்றும் உரிம அறிவிப்பை வைத்திருக்க வேண்டும்.',
    },
  };

  static String moduleTitle(LearningModule m, AppLanguage lang) =>
      lang == AppLanguage.tamil ? (_moduleTa[m.id]?['title'] ?? m.title) : m.title;

  static String moduleSubtitle(LearningModule m, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_moduleTa[m.id]?['subtitle'] ?? m.subtitle)
          : m.subtitle;

  static String lessonTitle(LearningLesson l, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_lessonTa[l.id]?['title'] as String? ?? l.title)
          : l.title;

  static String lessonSummary(LearningLesson l, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_lessonTa[l.id]?['summary'] as String? ?? l.summary)
          : l.summary;

  static List<String> lessonKeyPoints(LearningLesson l, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_lessonTa[l.id]?['keyPoints'] as List<String>? ?? l.keyPoints)
          : l.keyPoints;

  static String lessonExampleTitle(LearningLesson l, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_lessonTa[l.id]?['exampleTitle'] as String? ??
              l.practicalExampleTitle)
          : l.practicalExampleTitle;

  static String lessonExample(LearningLesson l, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_lessonTa[l.id]?['example'] as String? ?? l.practicalExample)
          : l.practicalExample;

  static String quizPackTitle(QuizPack p, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_quizPackTa[p.id]?['title'] ?? p.title)
          : p.title;

  static String quizPackDescription(QuizPack p, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_quizPackTa[p.id]?['description'] ?? p.description)
          : p.description;

  static String questionPrompt(QuizQuestionItem q, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_questionTa[q.id]?['prompt'] as String? ?? q.prompt)
          : q.prompt;

  static String? questionScenario(QuizQuestionItem q, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_questionTa[q.id]?['scenario'] as String? ?? q.scenarioContext)
          : q.scenarioContext;

  static List<String> questionOptions(QuizQuestionItem q, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_questionTa[q.id]?['options'] as List<String>? ?? q.options)
          : q.options;

  static String questionExplanation(QuizQuestionItem q, AppLanguage lang) =>
      lang == AppLanguage.tamil
          ? (_questionTa[q.id]?['explanation'] as String? ?? q.explanation)
          : q.explanation;
}
