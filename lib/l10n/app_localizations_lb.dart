// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Luxembourgish Letzeburgesch (`lb`).
class AppLocalizationsLb extends AppLocalizations {
  AppLocalizationsLb([String locale = 'lb']) : super(locale);

  @override
  String get logoSemantics => 'Talkpuppy-Logo';

  @override
  String startupFailed(String error) {
    return 'Talkpuppy konnt net starten:\n$error';
  }

  @override
  String get settingsTooltip => 'Astellungen';

  @override
  String get switchModelTooltip => 'Modell wiesselen';

  @override
  String get manageModelsEllipsis => 'Modeller verwalten…';

  @override
  String get manageModels => 'Modeller verwalten';

  @override
  String get installModel => 'Modell installéieren';

  @override
  String get noModel => 'Kee Modell';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Ofbriechen';

  @override
  String get delete => 'Läschen';

  @override
  String get copy => 'Kopéieren';

  @override
  String get share => 'Deelen';

  @override
  String get record => 'Ophuelen';

  @override
  String get stopRecording => 'Stopp';

  @override
  String get transcribing => 'Gëtt transkribéiert…';

  @override
  String get newRecording => 'Nei Opnam';

  @override
  String get continueRecording => 'Weider ophuelen';

  @override
  String get transcriptLabel => 'Transkript';

  @override
  String get emptyTranscript => 'Nach keng Opnam.\nTipp ënnen op de Mikro.';

  @override
  String get noTextRecognized => '(keen Text erkannt)';

  @override
  String get retranscribe => 'Nei transkribéieren';

  @override
  String get today => 'Haut';

  @override
  String get yesterday => 'Gëschter';

  @override
  String get welcomeTitle => 'Wëllkomm bei Talkpuppy';

  @override
  String get welcomeBody =>
      'Wiel e Sproochmodell fir d\'Transkriptioun. En leeft komplett op dengem Apparat, ouni Internet.';

  @override
  String get recommended => 'Recommandéiert';

  @override
  String get preparing => 'Gëtt virbereet…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Eroflueden a lassleeën';

  @override
  String get download => 'Eroflueden';

  @override
  String get modelUpgradeTitle => 'Neie Sproochmodell disponibel';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel ersetzt $oldModel. Den Download ass $size MB grouss. $oldModel funktionéiert bis dohin weider a gëtt duerno geläscht. Am beschten iwwer WLAN.';
  }

  @override
  String get later => 'Méi spéit';

  @override
  String modelRetiredNote(String newModel) {
    return 'Ersat duerch $newModel. Du kanns et weider benotzen, mee nom Läsche kann et net méi erofgeluede ginn.';
  }

  @override
  String downloadFailed(String error) {
    return 'Eroflueden ass feelgeschloen: $error';
  }

  @override
  String get modelsTitle => 'Modeller';

  @override
  String get deleteModelTitle => 'Modell läschen?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model gëtt vun dësem Apparat geläscht ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Ganz präzis a séier. Den Text erschéngt, soubal s de d\'Opnam stopps. 25 europäesch Sproochen, automatesch erkannt; d\'Sprooch ka net festgeluecht ginn. Groussen Download, fir Handyen mat mindestens 6 GB RAM.';

  @override
  String get modelDescWhisperSmall =>
      'Déi meescht Sproochen (99), automatesch erkannt oder festgeluecht. Gutt Präzisioun, awer méi lues wéi Parakeet, a bei Rou oder Kaméidi kann et heiansdo Wierder erfannen. Fir Handyen mat mindestens 4 GB RAM.';

  @override
  String get modelDescWhisperBase =>
      'Klengen Download fir méi al Handyen. 99 Sproochen, automatesch erkannt oder festgeluecht. Merklech manner präzis wéi Whisper Small. Fir Handyen mat mindestens 3 GB RAM.';

  @override
  String get modelDescWhisperTiny =>
      'Am klengsten an am séiersten, leeft op praktesch all Handy. 99 Sproochen, automatesch erkannt oder festgeluecht. Am mannste präzis, am beschte fir kuerz, däitlech geschwate Notizen.';

  @override
  String get modelDescNemotron =>
      'Live-Virschau: den Text erschéngt schonn, wärend s de schwätz, an ass fäerdeg, soubal s de ophäls. 28 Sproochen, automatesch erkannt oder festgeluecht. Meeschtens e bësse manner präzis wéi Parakeet. Groussen Download, fir Handyen mat mindestens 6 GB RAM.';

  @override
  String get livePreviewLabel => 'Live-Virschau';

  @override
  String get livePreviewListening => 'Lauschtert…';

  @override
  String get languageLabel => 'Sprooch';

  @override
  String get auto => 'Auto';

  @override
  String get modelLabel => 'Modell';

  @override
  String get whisperRequired =>
      'Fir eng fix Sprooch brauchs de e Whisper- oder Nemotron-Modell.';

  @override
  String get downloadWhisperSmall => 'Whisper Small eroflueden';

  @override
  String get settingsTitle => 'Astellungen';

  @override
  String get appLanguageTitle => 'App-Sprooch';

  @override
  String get appLanguageSystem => 'Systemstandard';

  @override
  String get autoCopyTitle => 'Automatesch kopéieren';

  @override
  String get autoCopySubtitle =>
      'Den Text direkt no der Transkriptioun an d\'Zwëschenoflag leeën';

  @override
  String get hapticsTitle => 'Haptesche Feedback';

  @override
  String get minimizeToOverlay => 'Minimiséieren an Overlay weisen';

  @override
  String get overlaySetupTitle => 'Accessibilitéitsdéngscht aschalten';

  @override
  String get overlaySetupBody =>
      'Fir de Knäppchen iwwer aneren Apps ze weisen an den Text beim Cursor anzefügen, brauch Talkpuppy säin Accessibilitéitsdéngscht. En liest nëmmen d\'Feld, an deem s du grad tipps, an nëmmen, fir den Text anzefügen. Soss liest en näischt um Bildschierm, späichert näischt vun aneren Apps a schéckt näischt iergendwouhin.\n\nMaach um nächste Bildschierm „Talkpuppy“ op a schalt et an.';

  @override
  String get overlaySetupShortcut =>
      'Schalt just de Talkpuppy-Schalter an a looss d\'„Ofkiirzung“ aus: De Knäppchen erschéngt vum selwen.';

  @override
  String get shortcutHint =>
      'D\'„Ofkiirzung“ fir Talkpuppy ass un, dofir pinnt Android d\'App-Icon un de Bildschiermrand. Déi brauchs de net: De schwiewende Knäppchen erschéngt vum selwen. Schalt d\'„Ofkiirzung“ an den Accessibilitéitsastellunge vun Talkpuppy aus.';

  @override
  String get shortcutHintAction => 'Talkpuppy-Astellungen opmaachen';

  @override
  String get overlayOpenAccessibility =>
      'Accessibilitéitsastellungen opmaachen';

  @override
  String get overlayRestrictedHint =>
      'Schalter gro? Maach App-Info → ⋮ → „Ageschränkt Astellungen erlaben“ op a prob et nach eng Kéier.';

  @override
  String get defaultLanguageTitle => 'Standardsprooch fir nei Opnamen';

  @override
  String get defaultLanguageHint =>
      'Gëtt vu Whisper an Nemotron benotzt; Parakeet erkennt d\'Sprooch ëmmer automatesch.';

  @override
  String get licensesTitle => 'Lizenzen';

  @override
  String get licensesSubtitle => 'Benotzt Software a Modeller';

  @override
  String get licensesLegalese =>
      'Spriecherkennung mat sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) a Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy baut op Open-Source-Software an op oppe lizenzéiert Sproochmodeller op.';

  @override
  String get licensesSpeechModels => 'Sproochmodeller';

  @override
  String get licensesSoftware => 'Software';

  @override
  String get licensesPackages => 'Flutter an aner Open-Source-Paketen';

  @override
  String get licensesShowAll => 'All Lizenztexter uweisen';

  @override
  String get deleteAllTitle => 'All Opnamen läschen';

  @override
  String get deleteAllConfirmTitle => 'All Opnamen läschen?';

  @override
  String get deleteAllConfirmBody =>
      'All Transkripter an Opnamen ginn definitiv geläscht.';

  @override
  String get errorMicPermission =>
      'Keen Zougrëff op de Mikro. Erlaab en an den Astellunge vun dengem Handy.';

  @override
  String get errorMicBusy =>
      'De Mikro gëtt grad benotzt, zum Beispill vun engem Telefonsgespréich. Probéier nom Gespréich nach eng Kéier.';

  @override
  String errorRecorderStart(String detail) {
    return 'D\'Opnam konnt net gestart ginn ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'D\'Opnam konnt net gestoppt ginn ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'D\'Transkriptioun ass feelgeschloen ($detail). D\'Opnam ass gespäichert a ka nei transkribéiert ginn.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Déi nei Transkriptioun ass feelgeschloen ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return '$model konnt net geluede ginn. Wann dat ëmmer erëm geschitt, läsch de Modell a lued en nei erof. ($detail)';
  }

  @override
  String get errorNoModel => 'Kee Modell gelueden.';

  @override
  String downloadAlreadyRunning(String model) {
    return '$model gëtt schonn erofgelueden.';
  }

  @override
  String get downloadCancelled => 'Eroflueden ofgebrach.';

  @override
  String get downloadNetworkError =>
      'Eroflueden ass feelgeschloen. Kontrolléier deng Internetverbindung a prouf nach eng Kéier.';

  @override
  String get downloadNotModelFile =>
      'De Server huet keng Modelldatei geschéckt (vläicht eng WLAN-Umeldungssäit). Kontrolléier däin Netzwierk a prouf nach eng Kéier.';

  @override
  String downloadCorrupt(String file) {
    return 'Déi erofgeluede Datei $file ass beschiedegt. Prouf nach eng Kéier.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Net genuch Späicher fir $model.';
  }

  @override
  String get voiceKeyboardTitle => 'Sproochtastatur';

  @override
  String get voiceKeyboardOn => 'Un. Wiesselt vun Ärer Tastatur dohin.';

  @override
  String get voiceKeyboardOff =>
      'Aus. Tippt, fir se an de Systemastellungen unzeschalten.';

  @override
  String get voiceKeyboardHintTitle => 'Iwwer d\'Tastatur diktéieren';

  @override
  String get voiceKeyboardHintBody =>
      'Schalt Talkpuppy als Sproochtastatur an, da mécht d\'Mikrofontast an HeliBoard, FlorisBoard oder anere kompatibelen Tastaturen se op. Android warnt, datt all Tastatur matliese kann, wat Dir tippt. Talkpuppy liest nëmmen d\'Zeechen niewent dem Cursor, fir d\'Espacen richteg ze setzen.';

  @override
  String get voiceKeyboardTurnOn => 'Uschalten';
}
