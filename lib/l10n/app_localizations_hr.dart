// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get logoSemantics => 'Logotip Talkpuppy';

  @override
  String startupFailed(String error) {
    return 'Talkpuppy se nije mogao pokrenuti:\n$error';
  }

  @override
  String get settingsTooltip => 'Postavke';

  @override
  String get switchModelTooltip => 'Promijeni model';

  @override
  String get manageModelsEllipsis => 'Upravljaj modelima…';

  @override
  String get manageModels => 'Upravljaj modelima';

  @override
  String get installModel => 'Instaliraj model';

  @override
  String get noModel => 'Nema modela';

  @override
  String get ok => 'U redu';

  @override
  String get cancel => 'Odustani';

  @override
  String get delete => 'Izbriši';

  @override
  String get copy => 'Kopiraj';

  @override
  String get share => 'Podijeli';

  @override
  String get record => 'Snimi';

  @override
  String get stopRecording => 'Zaustavi';

  @override
  String get transcribing => 'Transkribiram…';

  @override
  String get newRecording => 'Nova snimka';

  @override
  String get continueRecording => 'Nastavi snimati';

  @override
  String get transcriptLabel => 'Transkript';

  @override
  String get emptyTranscript => 'Još nema snimke.\nDodirni mikrofon ispod.';

  @override
  String get noTextRecognized => '(tekst nije prepoznat)';

  @override
  String get retranscribe => 'Ponovno transkribiraj';

  @override
  String get today => 'Danas';

  @override
  String get yesterday => 'Jučer';

  @override
  String get welcomeTitle => 'Dobro došli u Talkpuppy';

  @override
  String get welcomeBody =>
      'Odaberi govorni model za transkripciju. Radi u potpunosti na tvom uređaju, bez interneta.';

  @override
  String get recommended => 'Preporučeno';

  @override
  String get preparing => 'Pripremam…';

  @override
  String sizeMb(int size) {
    return '$size MB';
  }

  @override
  String downloadProgress(int received, int total) {
    return '$received MB / $total MB';
  }

  @override
  String get downloadAndStart => 'Preuzmi i započni';

  @override
  String get download => 'Preuzmi';

  @override
  String get modelUpgradeTitle => 'Dostupan je novi govorni model';

  @override
  String modelUpgradeBody(String newModel, String oldModel, int size) {
    return '$newModel zamjenjuje $oldModel. Preuzimanje: $size MB. $oldModel do tada i dalje radi, a zatim se briše. Najbolje putem Wi-Fi mreže.';
  }

  @override
  String get later => 'Kasnije';

  @override
  String modelRetiredNote(String newModel) {
    return 'Zamjenjuje ga $newModel. Možeš ga i dalje koristiti, ali nakon brisanja više se ne može preuzeti.';
  }

  @override
  String downloadFailed(String error) {
    return 'Preuzimanje nije uspjelo: $error';
  }

  @override
  String get modelsTitle => 'Modeli';

  @override
  String get deleteModelTitle => 'Izbrisati model?';

  @override
  String deleteModelBody(String model, int size) {
    return '$model bit će izbrisan s ovog uređaja ($size MB).';
  }

  @override
  String get modelDescParakeet =>
      'Vrlo točan i brz. Tekst se pojavljuje kada zaustaviš snimanje. 25 europskih jezika, automatski prepoznatih; jezik se ne može fiksirati. Veliko preuzimanje, za telefone s najmanje 6 GB RAM-a.';

  @override
  String get modelDescWhisperSmall =>
      'Najviše jezika (99), automatski prepoznatih ili fiksiranih. Dobra točnost, ali sporiji od modela Parakeet, a pri tišini ili šumu ponekad može izmisliti riječi. Za telefone s najmanje 4 GB RAM-a.';

  @override
  String get modelDescWhisperBase =>
      'Malo preuzimanje za starije telefone. 99 jezika, automatski prepoznatih ili fiksiranih. Primjetno manje točan od modela Whisper Small. Za telefone s najmanje 3 GB RAM-a.';

  @override
  String get modelDescWhisperTiny =>
      'Najmanji i najbrži, radi na praktički svakom telefonu. 99 jezika, automatski prepoznatih ili fiksiranih. Najmanje točan, najbolji za kratke, jasno izgovorene bilješke.';

  @override
  String get modelDescNemotron =>
      'Pregled uživo: tekst se pojavljuje dok govoriš i spreman je čim prestaneš. 28 jezika, automatski prepoznatih ili fiksiranih. Obično malo manje točan od modela Parakeet. Veliko preuzimanje, za telefone s najmanje 6 GB RAM-a.';

  @override
  String get livePreviewLabel => 'Pregled uživo';

  @override
  String get livePreviewListening => 'Slušam…';

  @override
  String get languageLabel => 'Jezik';

  @override
  String get auto => 'Automatski';

  @override
  String get modelLabel => 'Model';

  @override
  String get whisperRequired =>
      'Za fiksni jezik potreban je model Whisper ili Nemotron.';

  @override
  String get downloadWhisperSmall => 'Preuzmi Whisper Small';

  @override
  String get settingsTitle => 'Postavke';

  @override
  String get appLanguageTitle => 'Jezik aplikacije';

  @override
  String get appLanguageSystem => 'Zadano sustavom';

  @override
  String get autoCopyTitle => 'Kopiraj automatski';

  @override
  String get autoCopySubtitle =>
      'Stavi tekst u međuspremnik odmah nakon transkripcije';

  @override
  String get hapticsTitle => 'Haptičke povratne informacije';

  @override
  String get minimizeToOverlay => 'Minimiziraj i prikaži preklop';

  @override
  String get overlaySetupTitle => 'Uključi uslugu pristupačnosti';

  @override
  String get overlaySetupBody =>
      'Da bi prikazao gumb iznad drugih aplikacija i umetnuo tekst na mjesto kursora, Talkpuppy treba svoju uslugu pristupačnosti. Čita samo polje u kojem upravo pišeš, i to samo radi umetanja teksta. Ne čita ništa drugo na zaslonu, ne sprema ništa iz drugih aplikacija i ništa nikamo ne šalje.\n\nNa sljedećem zaslonu otvori „Talkpuppy” i uključi ga.';

  @override
  String get overlaySetupShortcut =>
      'Uključi samo prekidač za Talkpuppy i ostavi „Prečac” isključen: gumb se pojavljuje sam.';

  @override
  String get shortcutHint =>
      '„Prečac” za Talkpuppy je uključen, pa Android prikvačuje ikonu aplikacije na rub zaslona. Ne treba ti: plutajući gumb pojavljuje se sam. Isključi „Prečac” u postavkama pristupačnosti za Talkpuppy.';

  @override
  String get shortcutHintAction => 'Otvori postavke za Talkpuppy';

  @override
  String get overlayOpenAccessibility => 'Otvori postavke pristupačnosti';

  @override
  String get overlayRestrictedHint =>
      'Prekidač je siv? Otvori Informacije o aplikaciji → ⋮ → „Dopusti ograničene postavke” i pokušaj ponovno.';

  @override
  String get defaultLanguageTitle => 'Zadani jezik za nove snimke';

  @override
  String get defaultLanguageHint =>
      'Koriste ga modeli Whisper i Nemotron; Parakeet uvijek automatski prepoznaje jezik.';

  @override
  String get licensesTitle => 'Licence';

  @override
  String get licensesSubtitle => 'Korišteni softver i modeli';

  @override
  String get licensesLegalese =>
      'Prepoznavanje govora pomoću sherpa-onnx, Parakeet (NVIDIA/Moondream, CC BY 4.0), Nemotron (NVIDIA, OpenMDW 1.1) i Whisper (OpenAI, MIT).';

  @override
  String get licensesIntro =>
      'Talkpuppy je izgrađen na softveru otvorenog koda i govornim modelima s otvorenim licencama.';

  @override
  String get licensesSpeechModels => 'Govorni modeli';

  @override
  String get licensesSoftware => 'Softver';

  @override
  String get licensesPackages => 'Flutter i drugi paketi otvorenog koda';

  @override
  String get licensesShowAll => 'Prikaži sve tekstove licenci';

  @override
  String get deleteAllTitle => 'Izbriši sve snimke';

  @override
  String get deleteAllConfirmTitle => 'Izbrisati sve snimke?';

  @override
  String get deleteAllConfirmBody =>
      'Svi transkripti i snimke bit će trajno izbrisani.';

  @override
  String get errorMicPermission =>
      'Nema pristupa mikrofonu. Dopusti ga u postavkama telefona.';

  @override
  String get errorMicBusy =>
      'Mikrofon je trenutačno zauzet, na primjer telefonskim pozivom. Pokušaj ponovno nakon razgovora.';

  @override
  String errorRecorderStart(String detail) {
    return 'Snimanje se nije moglo pokrenuti ($detail).';
  }

  @override
  String errorRecorderStop(String detail) {
    return 'Snimanje se nije moglo zaustaviti ($detail).';
  }

  @override
  String errorTranscription(String detail) {
    return 'Transkripcija nije uspjela ($detail). Snimka je spremljena i može se ponovno transkribirati.';
  }

  @override
  String errorRetranscribe(String detail) {
    return 'Ponovna transkripcija nije uspjela ($detail).';
  }

  @override
  String errorModelLoad(String model, String detail) {
    return 'Model $model nije se mogao učitati. Ako se to ponavlja, izbriši model i ponovno ga preuzmi. ($detail)';
  }

  @override
  String get errorNoModel => 'Nijedan model nije učitan.';

  @override
  String downloadAlreadyRunning(String model) {
    return '$model se već preuzima.';
  }

  @override
  String get downloadCancelled => 'Preuzimanje otkazano.';

  @override
  String get downloadNetworkError =>
      'Preuzimanje nije uspjelo. Provjeri internetsku vezu i pokušaj ponovno.';

  @override
  String get downloadNotModelFile =>
      'Poslužitelj nije vratio datoteku modela (možda stranica za prijavu na Wi-Fi). Provjeri mrežu i pokušaj ponovno.';

  @override
  String downloadCorrupt(String file) {
    return 'Preuzeta datoteka $file je oštećena. Pokušaj ponovno.';
  }

  @override
  String downloadNoSpace(String model) {
    return 'Nema dovoljno prostora za $model.';
  }

  @override
  String get voiceKeyboardTitle => 'Glasovna tipkovnica';

  @override
  String get voiceKeyboardOn =>
      'Uključena. Prebacite se na nju sa svoje tipkovnice.';

  @override
  String get voiceKeyboardOff =>
      'Isključena. Dodirnite da je uključite u postavkama sustava.';

  @override
  String get voiceKeyboardHintTitle => 'Diktirajte s tipkovnice';

  @override
  String get voiceKeyboardHintBody =>
      'Uključite Talkpuppy kao glasovnu tipkovnicu i otvarat će je tipka mikrofona u HeliBoardu, FlorisBoardu ili drugim kompatibilnim tipkovnicama. Android upozorava da svaka tipkovnica može prikupljati ono što tipkate. Talkpuppy čita samo znakove uz pokazivač, radi ispravnih razmaka.';

  @override
  String get voiceKeyboardTurnOn => 'Uključi';
}
