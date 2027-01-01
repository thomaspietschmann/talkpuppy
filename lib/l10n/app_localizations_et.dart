// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Estonian (`et`).
class AppLocalizationsEt extends AppLocalizations {
  AppLocalizationsEt([String locale = 'et']) : super(locale);

  @override
  String get logoSemantics => 'Talkpuppy logo';

  @override
  String startupFailed(String error) {
    return 'Talkpuppy käivitamine ebaõnnestus:\n$error';
  }

  @override
  String get settingsTooltip => 'Seaded';

  @override
  String get switchModelTooltip => 'Vaheta mudelit';

  @override
  String get manageModelsEllipsis => 'Halda mudeleid…';

  @override
  String get manageModels => 'Halda mudeleid';

  @override
  String get installModel => 'Paigalda mudel';

  @override
  String get noModel => 'Mudel puudub';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Tühista';

  @override
  String get delete => 'Kustuta';

  @override
  String get copy => 'Kopeeri';

  @override
  String get share => 'Jaga';

  @override
  String get record => 'Salvesta';

  @override
  String get stopRecording => 'Peata';

  @override
  String get transcribing => 'Transkribeerin…';

  @override
  String get newRecording => 'Uus salvestus';

  @override
  String get continueRecording => 'Jätka salvestamist';

  @override
  String get transcriptLabel => 'Tekst';

  @override
  String get emptyTranscript =>
      'Salvestusi veel pole.\nPuuduta allolevat mikrofoni.';

  @override
  String get noTextRecognized => '(teksti ei tuvastatud)';

  @override
  String get retranscribe => 'Tuvasta uuesti';

  @override
  String get today => 'Täna';

  @override
  String get yesterday => 'Eile';

  @override
  String get welcomeTitle => 'Tere tulemast Talkpuppysse';

  @override
  String get welcomeBody =>
      'Vali transkribeerimiseks kõnemudel. See töötab täielikult sinu seadmes, internetti pole vaja.';

  @override
  String get recommended => 'Soovitatud';

  @override
  String get preparing => 'Ettevalmistamine…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Laadi alla ja alusta';

  @override
  String get download => 'Laadi alla';

  @override
  String get modelUpgradeTitle => 'Saadaval on uus kõnemudel';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel asendab mudelit $oldModel. Allalaadimise maht on $size MB. $oldModel töötab seni edasi ja kustutatakse seejärel. Soovitatavalt Wi-Fi kaudu.';
  }

  @override
  String get later => 'Hiljem';

  @override
  String modelRetiredNote(String newModel) {
    return 'Asendatud mudeliga $newModel. Võid seda edasi kasutada, kuid pärast kustutamist ei saa seda uuesti alla laadida.';
  }

  @override
  String downloadFailed(String error) {
    return 'Allalaadimine ebaõnnestus: $error';
  }

  @override
  String get modelsTitle => 'Mudelid';

  @override
  String get deleteModelTitle => 'Kas kustutada mudel?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model kustutatakse sellest seadmest ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Väga täpne ja kiire. Tekst ilmub, kui salvestamise lõpetad. 25 Euroopa keelt, tuvastatakse automaatselt; keelt ei saa fikseerida. Suur allalaadimine, telefonidele, millel on vähemalt 6 GB RAM-i.';

  @override
  String get modelDescWhisperSmall =>
      'Kõige rohkem keeli (99), tuvastatakse automaatselt või fikseeritakse. Hea täpsus, kuid aeglasem kui Parakeet ning vaikuse või müra korral võib vahel sõnu välja mõelda. Telefonidele, millel on vähemalt 4 GB RAM-i.';

  @override
  String get modelDescWhisperBase =>
      'Väike allalaadimine vanematele telefonidele. 99 keelt, tuvastatakse automaatselt või fikseeritakse. Märgatavalt ebatäpsem kui Whisper Small. Telefonidele, millel on vähemalt 3 GB RAM-i.';

  @override
  String get modelDescWhisperTiny =>
      'Kõige väiksem ja kiirem, töötab praktiliselt igas telefonis. 99 keelt, tuvastatakse automaatselt või fikseeritakse. Kõige ebatäpsem, sobib kõige paremini lühikeste, selgelt räägitud märkmete jaoks.';

  @override
  String get modelDescNemotron =>
      'Reaalajas eelvaade: tekst ilmub juba rääkimise ajal ja on valmis kohe, kui lõpetad. 28 keelt, tuvastatakse automaatselt või fikseeritakse. Tavaliselt veidi ebatäpsem kui Parakeet. Suur allalaadimine, telefonidele, millel on vähemalt 6 GB RAM-i.';

  @override
  String get livePreviewLabel => 'Reaalajas eelvaade';

  @override
  String get livePreviewListening => 'Kuulan…';

  @override
  String get languageLabel => 'Keel';

  @override
  String get auto => 'Automaatne';

  @override
  String get modelLabel => 'Mudel';

  @override
  String get whisperRequired =>
      'Fikseeritud keele jaoks on vaja Whisper või Nemotron mudelit.';

  @override
  String get downloadWhisperSmall => 'Laadi alla Whisper Small';

  @override
  String get settingsTitle => 'Seaded';

  @override
  String get appLanguageTitle => 'Rakenduse keel';

  @override
  String get appLanguageSystem => 'Süsteemi vaikeseade';

  @override
  String get autoCopyTitle => 'Kopeeri automaatselt';

  @override
  String get autoCopySubtitle =>
      'Pane tekst lõikelauale kohe pärast transkribeerimist';

  @override
  String get hapticsTitle => 'Haptiline tagasiside';

  @override
  String get minimizeToOverlay => 'Minimeeri ja näita ülekatet';

  @override
  String get overlaySetupTitle => 'Lülita juurdepääsetavuse teenus sisse';

  @override
  String get overlaySetupBody =>
      'Et kuvada nuppu teiste rakenduste peal ja sisestada tekst kursori kohale, vajab Talkpuppy oma juurdepääsetavuse teenust. See loeb ainult välja, kuhu sa parajasti kirjutad, ja ainult teksti sisestamiseks. See ei loe ekraanilt midagi muud, ei salvesta midagi teistest rakendustest ega saada midagi kuhugi.\n\nAva järgmisel ekraanil „Talkpuppy“ ja lülita see sisse.';

  @override
  String get overlaySetupShortcut =>
      'Lülita sisse ainult Talkpuppy lüliti ja jäta „Otsetee“ välja: nupp ilmub ise.';

  @override
  String get shortcutHint =>
      'Talkpuppy „Otsetee“ on sees, seetõttu kinnitab Android rakenduse ikooni ekraani servale. Seda pole sul vaja: hõljuv nupp ilmub ise. Lülita „Otsetee“ Talkpuppy juurdepääsetavuse seadetes välja.';

  @override
  String get shortcutHintAction => 'Ava Talkpuppy seaded';

  @override
  String get overlayOpenAccessibility => 'Ava juurdepääsetavuse seaded';

  @override
  String get overlayRestrictedHint =>
      'Lüliti on hall? Ava Rakenduse teave → ⋮ → „Luba piiratud seaded“ ja proovi uuesti.';

  @override
  String get defaultLanguageTitle => 'Uute salvestuste vaikekeel';

  @override
  String get defaultLanguageHint =>
      'Kehtib Whisper ja Nemotron mudelitele; Parakeet tuvastab keele alati automaatselt.';

  @override
  String get licensesTitle => 'Litsentsid';

  @override
  String get licensesSubtitle => 'Kasutatud tarkvara ja mudelid';

  @override
  String get licensesLegalese =>
      'Kõnetuvastus: sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) ja Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy põhineb avatud lähtekoodiga tarkvaral ja avatud litsentsiga kõnemudelitel.';

  @override
  String get licensesSpeechModels => 'Kõnemudelid';

  @override
  String get licensesSoftware => 'Tarkvara';

  @override
  String get licensesPackages => 'Flutter ja muud avatud lähtekoodiga paketid';

  @override
  String get licensesShowAll => 'Näita kõiki litsentsitekste';

  @override
  String get deleteAllTitle => 'Kustuta kõik salvestused';

  @override
  String get deleteAllConfirmTitle => 'Kas kustutada kõik salvestused?';

  @override
  String get deleteAllConfirmBody =>
      'Kõik tekstid ja salvestused kustutatakse jäädavalt.';

  @override
  String get errorMicPermission =>
      'Mikrofonile puudub juurdepääs. Luba see telefoni seadetes.';

  @override
  String get errorMicBusy =>
      'Mikrofon on praegu kasutusel, näiteks telefonikõne tõttu. Proovi pärast kõnet uuesti.';

  @override
  String errorRecorderStart(String detail) {
    return 'Salvestamist ei õnnestunud alustada ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'Salvestamist ei õnnestunud peatada ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'Transkribeerimine ebaõnnestus ($detail). Salvestus on alles ja selle saab uuesti tuvastada.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Uuesti tuvastamine ebaõnnestus ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return 'Mudelit $model ei õnnestunud laadida. Kui see kordub, kustuta mudel ja laadi see uuesti alla. ($detail)';
  }

  @override
  String get errorNoModel => 'Ühtegi mudelit pole laaditud.';

  @override
  String downloadAlreadyRunning(String model) {
    return '$model laaditakse juba alla.';
  }

  @override
  String get downloadCancelled => 'Allalaadimine tühistati.';

  @override
  String get downloadNetworkError =>
      'Allalaadimine ebaõnnestus. Kontrolli internetiühendust ja proovi uuesti.';

  @override
  String get downloadNotModelFile =>
      'Server ei tagastanud mudelifaili (võib-olla Wi-Fi sisselogimislehe). Kontrolli võrku ja proovi uuesti.';

  @override
  String downloadCorrupt(String file) {
    return 'Allalaaditud fail $file on rikutud. Proovi uuesti.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Mudeli $model jaoks pole piisavalt salvestusruumi.';
  }

  @override
  String get voiceKeyboardTitle => 'Häälklaviatuur';

  @override
  String get voiceKeyboardOn => 'Sees. Lülitu sellele oma klaviatuurilt.';

  @override
  String get voiceKeyboardOff =>
      'Väljas. Puuduta, et see süsteemiseadetes sisse lülitada.';

  @override
  String get voiceKeyboardHintTitle => 'Dikteeri klaviatuurilt';

  @override
  String get voiceKeyboardHintBody =>
      'Lülita Talkpuppy häälklaviatuurina sisse ja selle avab HeliBoardi, FlorisBoardi või muu ühilduva klaviatuuri mikrofoniklahv. Android hoiatab, et iga klaviatuur võib koguda sinu trükitut. Talkpuppy loeb ainult kursori kõrval olevaid märke, et tühikud õigesse kohta panna.';

  @override
  String get voiceKeyboardTurnOn => 'Lülita sisse';
}
