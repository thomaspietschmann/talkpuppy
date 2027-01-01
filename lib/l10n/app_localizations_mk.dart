// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Macedonian (`mk`).
class AppLocalizationsMk extends AppLocalizations {
  AppLocalizationsMk([String locale = 'mk']) : super(locale);

  @override
  String get logoSemantics => 'Лого на Talkpuppy';

  @override
  String startupFailed(String error) {
    return 'Talkpuppy не можеше да се стартува:\n$error';
  }

  @override
  String get settingsTooltip => 'Поставки';

  @override
  String get switchModelTooltip => 'Промени модел';

  @override
  String get manageModelsEllipsis => 'Управувај со модели…';

  @override
  String get manageModels => 'Управувај со модели';

  @override
  String get installModel => 'Инсталирај модел';

  @override
  String get noModel => 'Нема модел';

  @override
  String get ok => 'Во ред';

  @override
  String get cancel => 'Откажи';

  @override
  String get delete => 'Избриши';

  @override
  String get copy => 'Копирај';

  @override
  String get share => 'Сподели';

  @override
  String get record => 'Снимај';

  @override
  String get stopRecording => 'Запри';

  @override
  String get transcribing => 'Транскрибирам…';

  @override
  String get newRecording => 'Нова снимка';

  @override
  String get continueRecording => 'Продолжи со снимање';

  @override
  String get transcriptLabel => 'Транскрипт';

  @override
  String get emptyTranscript =>
      'Сè уште нема снимка.\nДопри го микрофонот долу.';

  @override
  String get noTextRecognized => '(не е препознаен текст)';

  @override
  String get retranscribe => 'Транскрибирај повторно';

  @override
  String get today => 'Денес';

  @override
  String get yesterday => 'Вчера';

  @override
  String get welcomeTitle => 'Добредојде во Talkpuppy';

  @override
  String get welcomeBody =>
      'Избери говорен модел за транскрипција. Работи целосно на твојот уред, без интернет.';

  @override
  String get recommended => 'Препорачано';

  @override
  String get preparing => 'Се подготвува…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Преземи и започни';

  @override
  String get download => 'Преземи';

  @override
  String get modelUpgradeTitle => 'Достапен е нов говорен модел';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel го заменува $oldModel. Преземање: $size MB. $oldModel дотогаш продолжува да работи, а потоа се брише. Најдобро преку Wi-Fi.';
  }

  @override
  String get later => 'Подоцна';

  @override
  String modelRetiredNote(String newModel) {
    return 'Заменет со $newModel. Можеш и понатаму да го користиш, но по бришењето не може повторно да се преземе.';
  }

  @override
  String downloadFailed(String error) {
    return 'Преземањето не успеа: $error';
  }

  @override
  String get modelsTitle => 'Модели';

  @override
  String get deleteModelTitle => 'Да се избрише моделот?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model ќе биде избришан од овој уред ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Многу прецизен и брз. Текстот се појавува штом ќе ја запреш снимката. 25 европски јазици, автоматски препознаени; јазикот не може да се фиксира. Големо преземање, за телефони со најмалку 6 GB RAM.';

  @override
  String get modelDescWhisperSmall =>
      'Најмногу јазици (99), автоматски препознаени или фиксирани. Добра прецизност, но побавен од Parakeet, а при тишина или шум понекогаш може да измисли зборови. За телефони со најмалку 4 GB RAM.';

  @override
  String get modelDescWhisperBase =>
      'Мало преземање за постари телефони. 99 јазици, автоматски препознаени или фиксирани. Забележливо помалку прецизен од Whisper Small. За телефони со најмалку 3 GB RAM.';

  @override
  String get modelDescWhisperTiny =>
      'Најмал и најбрз, работи на речиси секој телефон. 99 јазици, автоматски препознаени или фиксирани. Најмалку прецизен, најдобар за кратки, јасно изговорени белешки.';

  @override
  String get modelDescNemotron =>
      'Преглед во живо: текстот се појавува додека зборуваш и е готов штом ќе престанеш. 28 јазици, автоматски препознаени или фиксирани. Обично малку помалку прецизен од Parakeet. Големо преземање, за телефони со најмалку 6 GB RAM.';

  @override
  String get livePreviewLabel => 'Преглед во живо';

  @override
  String get livePreviewListening => 'Слуша…';

  @override
  String get languageLabel => 'Јазик';

  @override
  String get auto => 'Автоматски';

  @override
  String get modelLabel => 'Модел';

  @override
  String get whisperRequired =>
      'За фиксен јазик е потребен Whisper или Nemotron модел.';

  @override
  String get downloadWhisperSmall => 'Преземи Whisper Small';

  @override
  String get settingsTitle => 'Поставки';

  @override
  String get appLanguageTitle => 'Јазик на апликацијата';

  @override
  String get appLanguageSystem => 'Системски стандард';

  @override
  String get autoCopyTitle => 'Копирај автоматски';

  @override
  String get autoCopySubtitle =>
      'Стави го текстот во меѓумеморијата веднаш по транскрипцијата';

  @override
  String get hapticsTitle => 'Хаптички повратни информации';

  @override
  String get minimizeToOverlay => 'Минимизирај и прикажи преклоп';

  @override
  String get overlaySetupTitle => 'Вклучи ја услугата за пристапност';

  @override
  String get overlaySetupBody =>
      'За да го прикаже копчето над другите апликации и да го внесе текстот на местото на курсорот, на Talkpuppy му е потребна неговата услуга за пристапност. Го чита само полето во кое пишуваш, и тоа само за да го внесе текстот. Не чита ништо друго на екранот, не зачувува ништо од други апликации и не испраќа ништо никаде.\n\nНа следниот екран отвори „Talkpuppy“ и вклучи го.';

  @override
  String get overlaySetupShortcut =>
      'Вклучи го само прекинувачот за Talkpuppy и остави ја „Кратенка“ исклучена: копчето се појавува само.';

  @override
  String get shortcutHint =>
      '„Кратенка“ за Talkpuppy е вклучена, затоа Android ја закачува иконата на апликацијата на работ од екранот. Не ти треба: лебдечкото копче се појавува само. Исклучи ја „Кратенка“ во поставките за пристапност на Talkpuppy.';

  @override
  String get shortcutHintAction => 'Отвори ги поставките на Talkpuppy';

  @override
  String get overlayOpenAccessibility => 'Отвори ги поставките за пристапност';

  @override
  String get overlayRestrictedHint =>
      'Прекинувачот е сив? Отвори Информации за апликацијата → ⋮ → „Дозволи ограничени поставки“ и обиди се повторно.';

  @override
  String get defaultLanguageTitle => 'Стандарден јазик за нови снимки';

  @override
  String get defaultLanguageHint =>
      'Го користат Whisper и Nemotron моделите; Parakeet секогаш автоматски го препознава јазикот.';

  @override
  String get licensesTitle => 'Лиценци';

  @override
  String get licensesSubtitle => 'Користен софтвер и модели';

  @override
  String get licensesLegalese =>
      'Препознавање говор со sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) и Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy е изграден врз софтвер со отворен код и говорни модели со отворени лиценци.';

  @override
  String get licensesSpeechModels => 'Говорни модели';

  @override
  String get licensesSoftware => 'Софтвер';

  @override
  String get licensesPackages => 'Flutter и други пакети со отворен код';

  @override
  String get licensesShowAll => 'Прикажи ги сите текстови на лиценците';

  @override
  String get deleteAllTitle => 'Избриши ги сите снимки';

  @override
  String get deleteAllConfirmTitle => 'Да се избришат сите снимки?';

  @override
  String get deleteAllConfirmBody =>
      'Сите транскрипти и снимки ќе бидат трајно избришани.';

  @override
  String get errorMicPermission =>
      'Нема пристап до микрофонот. Дозволи го во поставките на телефонот.';

  @override
  String get errorMicBusy =>
      'Микрофонот моментално е зафатен, на пример од телефонски повик. Обиди се повторно по разговорот.';

  @override
  String errorRecorderStart(String detail) {
    return 'Снимањето не можеше да започне ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'Снимањето не можеше да се запре ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'Транскрипцијата не успеа ($detail). Снимката е зачувана и може повторно да се транскрибира.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Повторната транскрипција не успеа ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return '$model не можеше да се вчита. Ако ова се повторува, избриши го моделот и преземи го повторно. ($detail)';
  }

  @override
  String get errorNoModel => 'Нема вчитан модел.';

  @override
  String downloadAlreadyRunning(String model) {
    return '$model веќе се презема.';
  }

  @override
  String get downloadCancelled => 'Преземањето е откажано.';

  @override
  String get downloadNetworkError =>
      'Преземањето не успеа. Провери ја интернет врската и обиди се повторно.';

  @override
  String get downloadNotModelFile =>
      'Серверот не врати датотека на модел (можеби страница за најава на Wi-Fi). Провери ја мрежата и обиди се повторно.';

  @override
  String downloadCorrupt(String file) {
    return 'Преземената датотека $file е оштетена. Обиди се повторно.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Нема доволно простор за $model.';
  }

  @override
  String get voiceKeyboardTitle => 'Гласовна тастатура';

  @override
  String get voiceKeyboardOn =>
      'Вклучена. Префрлете се на неа од вашата тастатура.';

  @override
  String get voiceKeyboardOff =>
      'Исклучена. Допрете за да ја вклучите во системските поставки.';

  @override
  String get voiceKeyboardHintTitle => 'Диктирајте од тастатурата';

  @override
  String get voiceKeyboardHintBody =>
      'Вклучете го Talkpuppy како гласовна тастатура и копчето за микрофон во HeliBoard, FlorisBoard или други компатибилни тастатури ќе ја отвора. Android предупредува дека секоја тастатура може да го собира она што го пишувате. Talkpuppy ги чита само знаците до курсорот, за правилни празни места.';

  @override
  String get voiceKeyboardTurnOn => 'Вклучи';
}
