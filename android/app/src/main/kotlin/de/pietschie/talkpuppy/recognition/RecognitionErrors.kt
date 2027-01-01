package de.pietschie.talkpuppy.recognition

import android.speech.SpeechRecognizer
import de.pietschie.talkpuppy.dictation.DictationError

/** Talkpuppy's outcomes in `SpeechRecognizer`'s terms. */
object RecognitionErrors {
    fun of(error: DictationError): Int = when (error) {
        DictationError.MICROPHONE -> SpeechRecognizer.ERROR_AUDIO
        DictationError.BUSY -> SpeechRecognizer.ERROR_RECOGNIZER_BUSY
        DictationError.NO_MODEL,
        DictationError.MODEL_LOAD,
        DictationError.TRANSCRIPTION,
        DictationError.STARTUP,
        -> SpeechRecognizer.ERROR_SERVER
    }

    /** An empty transcript: nothing said at all, or nothing understood. */
    fun ofSilence(heardSpeech: Boolean): Int =
        if (heardSpeech) SpeechRecognizer.ERROR_NO_MATCH else SpeechRecognizer.ERROR_SPEECH_TIMEOUT
}
