// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Icelandic (`is`).
class AppLocalizationsIs extends AppLocalizations {
  AppLocalizationsIs([String locale = 'is']) : super(locale);

  @override
  String get logoSemantics => 'Merki Talkpuppy';

  @override
  String startupFailed(String error) {
    return 'Ekki tókst að ræsa Talkpuppy:\n$error';
  }

  @override
  String get settingsTooltip => 'Stillingar';

  @override
  String get switchModelTooltip => 'Skipta um líkan';

  @override
  String get manageModelsEllipsis => 'Stjórna líkönum…';

  @override
  String get manageModels => 'Stjórna líkönum';

  @override
  String get installModel => 'Setja upp líkan';

  @override
  String get noModel => 'Ekkert líkan';

  @override
  String get ok => 'Í lagi';

  @override
  String get cancel => 'Hætta við';

  @override
  String get delete => 'Eyða';

  @override
  String get copy => 'Afrita';

  @override
  String get share => 'Deila';

  @override
  String get record => 'Taka upp';

  @override
  String get stopRecording => 'Stöðva';

  @override
  String get transcribing => 'Umritar…';

  @override
  String get newRecording => 'Ný upptaka';

  @override
  String get continueRecording => 'Halda upptöku áfram';

  @override
  String get transcriptLabel => 'Umritun';

  @override
  String get emptyTranscript =>
      'Engin upptaka enn.\nÝttu á hljóðnemann hér fyrir neðan.';

  @override
  String get noTextRecognized => '(enginn texti greindist)';

  @override
  String get retranscribe => 'Umrita aftur';

  @override
  String get today => 'Í dag';

  @override
  String get yesterday => 'Í gær';

  @override
  String get welcomeTitle => 'Velkomin í Talkpuppy';

  @override
  String get welcomeBody =>
      'Veldu talmálslíkan fyrir umritun. Það keyrir alfarið á tækinu þínu, engin nettenging nauðsynleg.';

  @override
  String get recommended => 'Mælt með';

  @override
  String get preparing => 'Undirbý…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Sækja og byrja';

  @override
  String get download => 'Sækja';

  @override
  String get modelUpgradeTitle => 'Nýtt tallíkan í boði';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel kemur í stað $oldModel. Niðurhalið er $size MB. $oldModel virkar áfram þangað til og er síðan eytt. Helst um Wi-Fi.';
  }

  @override
  String get later => 'Seinna';

  @override
  String modelRetiredNote(String newModel) {
    return '$newModel kemur í staðinn. Þú getur notað það áfram, en eftir eyðingu er ekki hægt að sækja það aftur.';
  }

  @override
  String downloadFailed(String error) {
    return 'Niðurhal mistókst: $error';
  }

  @override
  String get modelsTitle => 'Líkön';

  @override
  String get deleteModelTitle => 'Eyða líkani?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model verður eytt af þessu tæki ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Mjög nákvæmt og hratt. Textinn birtist þegar þú stöðvar upptökuna. 25 evrópsk tungumál, greind sjálfkrafa; ekki er hægt að festa tungumálið. Stórt niðurhal, fyrir síma með minnst 6 GB RAM.';

  @override
  String get modelDescWhisperSmall =>
      'Flest tungumál (99), greind sjálfkrafa eða fest. Góð nákvæmni, en hægara en Parakeet, og í þögn eða hávaða getur það stöku sinnum búið til orð. Fyrir síma með minnst 4 GB RAM.';

  @override
  String get modelDescWhisperBase =>
      'Lítið niðurhal fyrir eldri síma. 99 tungumál, greind sjálfkrafa eða fest. Greinilega ónákvæmara en Whisper Small. Fyrir síma með minnst 3 GB RAM.';

  @override
  String get modelDescWhisperTiny =>
      'Minnst og hraðast, keyrir á nánast hvaða síma sem er. 99 tungumál, greind sjálfkrafa eða fest. Ónákvæmast, best fyrir stuttar, skýrt talaðar glósur.';

  @override
  String get modelDescNemotron =>
      'Bein forskoðun: textinn birtist á meðan þú talar og er tilbúinn um leið og þú hættir. 28 tungumál, greind sjálfkrafa eða fest. Yfirleitt aðeins ónákvæmara en Parakeet. Stórt niðurhal, fyrir síma með minnst 6 GB RAM.';

  @override
  String get livePreviewLabel => 'Bein forskoðun';

  @override
  String get livePreviewListening => 'Hlustar…';

  @override
  String get languageLabel => 'Tungumál';

  @override
  String get auto => 'Sjálfvirkt';

  @override
  String get modelLabel => 'Líkan';

  @override
  String get whisperRequired =>
      'Fast tungumál krefst Whisper- eða Nemotron-líkans.';

  @override
  String get downloadWhisperSmall => 'Sækja Whisper Small';

  @override
  String get settingsTitle => 'Stillingar';

  @override
  String get appLanguageTitle => 'Tungumál forrits';

  @override
  String get appLanguageSystem => 'Sjálfgildi kerfis';

  @override
  String get autoCopyTitle => 'Afrita sjálfkrafa';

  @override
  String get autoCopySubtitle =>
      'Setja textann á klippiborðið strax eftir umritun';

  @override
  String get hapticsTitle => 'Snertisvörun';

  @override
  String get minimizeToOverlay => 'Lágmarka og sýna yfirlag';

  @override
  String get overlaySetupTitle => 'Kveiktu á aðgengisþjónustunni';

  @override
  String get overlaySetupBody =>
      'Til að birta hnappinn ofan á öðrum forritum og setja textann inn við bendilinn þarf Talkpuppy aðgengisþjónustuna sína. Hún les aðeins reitinn sem þú ert að skrifa í, og aðeins til að setja textann inn. Hún les ekkert annað á skjánum, vistar ekkert úr öðrum forritum og sendir ekkert neitt.\n\nOpnaðu „Talkpuppy“ á næsta skjá og kveiktu á því.';

  @override
  String get overlaySetupShortcut =>
      'Kveiktu aðeins á rofa Talkpuppy og hafðu slökkt á „Flýtileið“: hnappurinn birtist sjálfkrafa.';

  @override
  String get shortcutHint =>
      'Kveikt er á „Flýtileið“ fyrir Talkpuppy og því festir Android forritstáknið við skjábrúnina. Þú þarft hana ekki: fljótandi hnappurinn birtist sjálfkrafa. Slökktu á „Flýtileið“ í aðgengisstillingum Talkpuppy.';

  @override
  String get shortcutHintAction => 'Opna stillingar Talkpuppy';

  @override
  String get overlayOpenAccessibility => 'Opna aðgengisstillingar';

  @override
  String get overlayRestrictedHint =>
      'Er rofinn grár? Opnaðu Upplýsingar um forrit → ⋮ → „Leyfa takmarkaðar stillingar“ og reyndu svo aftur.';

  @override
  String get defaultLanguageTitle => 'Sjálfgefið tungumál fyrir nýjar upptökur';

  @override
  String get defaultLanguageHint =>
      'Whisper og Nemotron nota þetta; Parakeet greinir tungumálið alltaf sjálfkrafa.';

  @override
  String get licensesTitle => 'Leyfi';

  @override
  String get licensesSubtitle => 'Hugbúnaður og líkön sem eru notuð';

  @override
  String get licensesLegalese =>
      'Talgreining með sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) og Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy byggir á opnum hugbúnaði og talmálslíkönum með opnum leyfum.';

  @override
  String get licensesSpeechModels => 'Talmálslíkön';

  @override
  String get licensesSoftware => 'Hugbúnaður';

  @override
  String get licensesPackages => 'Flutter og aðrir opnir hugbúnaðarpakkar';

  @override
  String get licensesShowAll => 'Sýna alla leyfistexta';

  @override
  String get deleteAllTitle => 'Eyða öllum upptökum';

  @override
  String get deleteAllConfirmTitle => 'Eyða öllum upptökum?';

  @override
  String get deleteAllConfirmBody =>
      'Öllum umritunum og upptökum verður eytt varanlega.';

  @override
  String get errorMicPermission =>
      'Enginn aðgangur að hljóðnema. Leyfðu hann í stillingum símans.';

  @override
  String get errorMicBusy =>
      'Hljóðneminn er í notkun núna, til dæmis vegna símtals. Reyndu aftur eftir símtalið.';

  @override
  String errorRecorderStart(String detail) {
    return 'Ekki tókst að hefja upptöku ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'Ekki tókst að stöðva upptöku ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'Umritun mistókst ($detail). Upptakan er vistuð og hægt er að umrita hana aftur.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Endurumritun mistókst ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return 'Ekki tókst að hlaða $model. Ef þetta gerist aftur skaltu eyða líkaninu og sækja það aftur. ($detail)';
  }

  @override
  String get errorNoModel => 'Ekkert líkan hlaðið.';

  @override
  String downloadAlreadyRunning(String model) {
    return 'Nú þegar er verið að sækja $model.';
  }

  @override
  String get downloadCancelled => 'Hætt var við niðurhal.';

  @override
  String get downloadNetworkError =>
      'Niðurhal mistókst. Athugaðu nettenginguna og reyndu aftur.';

  @override
  String get downloadNotModelFile =>
      'Þjónninn skilaði ekki líkanaskrá (kannski innskráningarsíðu fyrir Wi-Fi). Athugaðu netið og reyndu aftur.';

  @override
  String downloadCorrupt(String file) {
    return 'Skráin $file sem var sótt er skemmd. Reyndu aftur.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Ekki nægt geymslupláss fyrir $model.';
  }

  @override
  String get voiceKeyboardTitle => 'Raddlyklaborð';

  @override
  String get voiceKeyboardOn =>
      'Kveikt. Skiptu yfir í það úr lyklaborðinu þínu.';

  @override
  String get voiceKeyboardOff =>
      'Slökkt. Ýttu til að kveikja á því í kerfisstillingum.';

  @override
  String get voiceKeyboardHintTitle => 'Lestu inn af lyklaborðinu';

  @override
  String get voiceKeyboardHintBody =>
      'Kveiktu á Talkpuppy sem raddlyklaborði, þá opnar hljóðnemalykillinn í HeliBoard, FlorisBoard eða öðrum samhæfum lyklaborðum það. Android varar við því að hvaða lyklaborð sem er geti safnað því sem þú skrifar. Talkpuppy les aðeins stafina við bendilinn til að bilin verði rétt.';

  @override
  String get voiceKeyboardTurnOn => 'Kveikja';
}
