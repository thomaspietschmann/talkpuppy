package de.pietschie.talkpuppy.recognition

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.RemoteException
import android.speech.RecognitionService
import android.speech.SpeechRecognizer
import de.pietschie.talkpuppy.dictation.DictationClient
import de.pietschie.talkpuppy.dictation.DictationError
import de.pietschie.talkpuppy.dictation.DictationSessions

/**
 * Talkpuppy behind Android's `SpeechRecognizer` API, for apps that bring
 * their own microphone UI. Stops on silence, as many of them never say
 * stop. The language is the one set in Talkpuppy, not the caller's (which
 * is usually just the phone's). Android checks the caller's microphone
 * permission.
 */
class TalkpuppyRecognitionService : RecognitionService() {
    private val sessions by lazy { DictationSessions.get(this) }
    private var sessionId: String? = null

    override fun onStartListening(recognizerIntent: Intent, listener: Callback) {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            report { listener.error(SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS) }
            return
        }
        val id = sessions.claim(Client(listener))
        if (id == null) {
            report { listener.error(SpeechRecognizer.ERROR_RECOGNIZER_BUSY) }
            return
        }
        sessionId = id
        sessions.begin(id, autoStop = true)
    }

    override fun onStopListening(listener: Callback) {
        sessionId?.let(sessions::stopWhenRecording)
    }

    override fun onCancel(listener: Callback) = cancel()

    override fun onDestroy() {
        cancel()
        super.onDestroy()
    }

    private fun cancel() {
        sessionId?.let(sessions::cancel)
        sessionId = null
    }

    /** The caller may be gone by the time we report back. */
    private fun report(call: () -> Unit) {
        try {
            call()
        } catch (_: RemoteException) {
            cancel()
        }
    }

    private inner class Client(private val listener: Callback) : DictationClient {
        private var heardSpeech = false

        override fun onRecording() = report { listener.readyForSpeech(Bundle()) }

        override fun onSpeech() {
            heardSpeech = true
            report { listener.beginningOfSpeech() }
        }

        override fun onTranscribing() = report { listener.endOfSpeech() }

        // Roughly the -2..10 dB range Google's recognizer reports.
        override fun onLevel(level: Float) = report { listener.rmsChanged(level * 12 - 2) }

        override fun onResult(text: String) {
            sessionId = null
            report {
                if (text.isEmpty()) {
                    listener.error(RecognitionErrors.ofSilence(heardSpeech))
                } else {
                    listener.results(
                        Bundle().apply {
                            putStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION, arrayListOf(text))
                        },
                    )
                }
            }
        }

        override fun onError(error: DictationError) {
            sessionId = null
            report { listener.error(RecognitionErrors.of(error)) }
        }
    }
}
