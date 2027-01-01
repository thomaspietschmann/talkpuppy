package de.pietschie.talkpuppy.recognition

import android.speech.SpeechRecognizer
import de.pietschie.talkpuppy.dictation.DictationError
import org.junit.Assert.assertEquals
import org.junit.Test

class RecognitionErrorsTest {
    @Test
    fun tellsCallersWhatTheyCanActOn() {
        assertEquals(SpeechRecognizer.ERROR_RECOGNIZER_BUSY, RecognitionErrors.of(DictationError.BUSY))
        assertEquals(SpeechRecognizer.ERROR_AUDIO, RecognitionErrors.of(DictationError.MICROPHONE))
        assertEquals(SpeechRecognizer.ERROR_SERVER, RecognitionErrors.of(DictationError.NO_MODEL))
    }

    @Test
    fun distinguishesSilenceFromNotUnderstood() {
        assertEquals(SpeechRecognizer.ERROR_SPEECH_TIMEOUT, RecognitionErrors.ofSilence(heardSpeech = false))
        assertEquals(SpeechRecognizer.ERROR_NO_MATCH, RecognitionErrors.ofSilence(heardSpeech = true))
    }
}
