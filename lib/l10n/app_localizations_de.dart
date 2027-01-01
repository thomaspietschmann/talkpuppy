// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get logoSemantics => 'Talkpuppy-Logo';

  @override
  String startupFailed(String error) {
    return 'Talkpuppy konnte nicht starten:\n$error';
  }

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get switchModelTooltip => 'Modell wechseln';

  @override
  String get manageModelsEllipsis => 'Modelle verwalten…';

  @override
  String get manageModels => 'Modelle verwalten';

  @override
  String get installModel => 'Modell installieren';

  @override
  String get noModel => 'Kein Modell';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get copy => 'Kopieren';

  @override
  String get share => 'Teilen';

  @override
  String get record => 'Aufnehmen';

  @override
  String get stopRecording => 'Stopp';

  @override
  String get transcribing => 'Transkribiere…';

  @override
  String get newRecording => 'Neue Aufnahme';

  @override
  String get continueRecording => 'Weiter aufnehmen';

  @override
  String get transcriptLabel => 'Transkript';

  @override
  String get emptyTranscript =>
      'Noch keine Aufnahme.\nTippe unten auf das Mikrofon.';

  @override
  String get noTextRecognized => '(kein Text erkannt)';

  @override
  String get retranscribe => 'Neu transkribieren';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get welcomeTitle => 'Willkommen bei Talkpuppy';

  @override
  String get welcomeBody =>
      'Wähle ein Sprachmodell für die Transkription. Es läuft komplett auf deinem Gerät, ganz ohne Internet.';

  @override
  String get recommended => 'Empfohlen';

  @override
  String get preparing => 'Wird vorbereitet…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Herunterladen und loslegen';

  @override
  String get download => 'Herunterladen';

  @override
  String get modelUpgradeTitle => 'Neues Sprachmodell verfügbar';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel ersetzt $oldModel. Der Download ist $size MB groß. $oldModel funktioniert bis dahin weiter und wird danach gelöscht. Am besten über WLAN laden.';
  }

  @override
  String get later => 'Später';

  @override
  String modelRetiredNote(String newModel) {
    return 'Wird durch $newModel ersetzt. Du kannst es weiter nutzen, aber nach dem Löschen nicht erneut herunterladen.';
  }

  @override
  String downloadFailed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get modelsTitle => 'Modelle';

  @override
  String get deleteModelTitle => 'Modell löschen?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model wird von diesem Gerät gelöscht ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Sehr genau und schnell. Der Text erscheint, sobald du die Aufnahme beendest. 25 europäische Sprachen, automatisch erkannt; die Sprache lässt sich nicht festlegen. Großer Download, für Handys mit mindestens 6 GB RAM.';

  @override
  String get modelDescWhisperSmall =>
      'Die meisten Sprachen (99), automatisch erkannt oder festgelegt. Gute Genauigkeit, aber langsamer als Parakeet, und bei Stille oder Rauschen erfindet es gelegentlich Wörter. Für Handys mit mindestens 4 GB RAM.';

  @override
  String get modelDescWhisperBase =>
      'Kleiner Download für ältere Handys. 99 Sprachen, automatisch erkannt oder festgelegt. Merklich ungenauer als Whisper Small. Für Handys mit mindestens 3 GB RAM.';

  @override
  String get modelDescWhisperTiny =>
      'Am kleinsten und schnellsten, läuft auf praktisch jedem Handy. 99 Sprachen, automatisch erkannt oder festgelegt. Am ungenauesten, am besten für kurze, deutlich gesprochene Notizen.';

  @override
  String get modelDescNemotron =>
      'Live-Vorschau: Der Text erscheint schon beim Sprechen und ist fertig, sobald du aufhörst. 28 Sprachen, automatisch erkannt oder festgelegt. Meist etwas ungenauer als Parakeet. Großer Download, für Handys mit mindestens 6 GB RAM.';

  @override
  String get livePreviewLabel => 'Live-Vorschau';

  @override
  String get livePreviewListening => 'Hört zu…';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get auto => 'Auto';

  @override
  String get modelLabel => 'Modell';

  @override
  String get whisperRequired =>
      'Für eine feste Sprache brauchst du ein Whisper- oder Nemotron-Modell.';

  @override
  String get downloadWhisperSmall => 'Whisper Small herunterladen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get appLanguageTitle => 'App-Sprache';

  @override
  String get appLanguageSystem => 'Systemstandard';

  @override
  String get autoCopyTitle => 'Automatisch kopieren';

  @override
  String get autoCopySubtitle =>
      'Text direkt nach der Transkription in die Zwischenablage legen';

  @override
  String get hapticsTitle => 'Haptisches Feedback';

  @override
  String get minimizeToOverlay => 'Minimieren und Overlay anzeigen';

  @override
  String get overlaySetupTitle => 'Bedienungshilfe einschalten';

  @override
  String get overlaySetupBody =>
      'Damit der Button über anderen Apps erscheint und den Text am Cursor einfügen kann, braucht Talkpuppy seine Bedienungshilfe. Sie liest nur das Textfeld, in dem du gerade tippst, und nur, um den Text einzufügen. Sie liest sonst nichts auf dem Bildschirm, speichert nichts aus anderen Apps und sendet nichts irgendwohin.\n\nÖffne im nächsten Bildschirm „Talkpuppy“ und schalte es ein.';

  @override
  String get overlaySetupShortcut =>
      'Schalte nur den Talkpuppy-Schalter ein und lass den „Kurzbefehl“ aus: Der Button erscheint von selbst.';

  @override
  String get shortcutHint =>
      'Der „Kurzbefehl“ für Talkpuppy ist an, deshalb heftet Android das App-Icon an den Bildschirmrand. Den brauchst du nicht: Der schwebende Button erscheint von selbst. Schalte den „Kurzbefehl“ in den Talkpuppy-Bedienungshilfen aus.';

  @override
  String get shortcutHintAction => 'Talkpuppy-Einstellungen öffnen';

  @override
  String get overlayOpenAccessibility => 'Bedienungshilfen öffnen';

  @override
  String get overlayRestrictedHint =>
      'Schalter ausgegraut? Öffne App-Info → ⋮ → „Eingeschränkte Einstellungen zulassen“ und versuch es noch einmal.';

  @override
  String get defaultLanguageTitle => 'Standardsprache für neue Aufnahmen';

  @override
  String get defaultLanguageHint =>
      'Wird von Whisper und Nemotron genutzt; Parakeet erkennt die Sprache immer automatisch.';

  @override
  String get licensesTitle => 'Lizenzen';

  @override
  String get licensesSubtitle => 'Verwendete Software und Modelle';

  @override
  String get licensesLegalese =>
      'Spracherkennung mit sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) und Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy baut auf Open-Source-Software und offen lizenzierten Sprachmodellen auf.';

  @override
  String get licensesSpeechModels => 'Sprachmodelle';

  @override
  String get licensesSoftware => 'Software';

  @override
  String get licensesPackages => 'Flutter und weitere Open-Source-Pakete';

  @override
  String get licensesShowAll => 'Alle Lizenztexte anzeigen';

  @override
  String get deleteAllTitle => 'Alle Aufnahmen löschen';

  @override
  String get deleteAllConfirmTitle => 'Alle Aufnahmen löschen?';

  @override
  String get deleteAllConfirmBody =>
      'Alle Transkripte und Aufnahmen werden endgültig gelöscht.';

  @override
  String get errorMicPermission =>
      'Kein Zugriff aufs Mikrofon. Bitte erlaube ihn in den Einstellungen deines Handys.';

  @override
  String get errorMicBusy =>
      'Das Mikrofon ist gerade belegt, zum Beispiel durch ein Telefonat. Versuch es nach dem Gespräch noch einmal.';

  @override
  String errorRecorderStart(String detail) {
    return 'Aufnahme konnte nicht gestartet werden ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'Aufnahme konnte nicht beendet werden ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'Transkription fehlgeschlagen ($detail). Die Aufnahme ist gespeichert und kann neu transkribiert werden.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Neue Transkription fehlgeschlagen ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return '$model konnte nicht geladen werden. Wenn das öfter passiert, lösche das Modell und lade es neu herunter. ($detail)';
  }

  @override
  String get errorNoModel => 'Kein Modell geladen.';

  @override
  String downloadAlreadyRunning(String model) {
    return '$model wird bereits heruntergeladen.';
  }

  @override
  String get downloadCancelled => 'Download abgebrochen.';

  @override
  String get downloadNetworkError =>
      'Download fehlgeschlagen. Bitte prüfe deine Internetverbindung und versuche es erneut.';

  @override
  String get downloadNotModelFile =>
      'Der Server hat keine Modelldatei geliefert (vielleicht eine WLAN-Anmeldeseite). Bitte prüfe dein Netzwerk und versuche es erneut.';

  @override
  String downloadCorrupt(String file) {
    return 'Die heruntergeladene Datei $file ist beschädigt. Bitte versuche es erneut.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Nicht genug Speicherplatz für $model.';
  }

  @override
  String get voiceKeyboardTitle => 'Sprachtastatur';

  @override
  String get voiceKeyboardOn => 'Ein. Wechsle von deiner Tastatur aus dorthin.';

  @override
  String get voiceKeyboardOff =>
      'Aus. Tippe, um sie in den Systemeinstellungen einzuschalten.';

  @override
  String get voiceKeyboardHintTitle => 'Über die Tastatur diktieren';

  @override
  String get voiceKeyboardHintBody =>
      'Schalte Talkpuppy als Sprachtastatur ein, dann öffnet die Mikrofontaste in HeliBoard, FlorisBoard oder anderen kompatiblen Tastaturen Talkpuppy. Android warnt, dass jede Tastatur mitlesen kann, was du tippst. Talkpuppy liest nur die Zeichen direkt am Cursor, um die Leerzeichen richtig zu setzen.';

  @override
  String get voiceKeyboardTurnOn => 'Einschalten';
}
