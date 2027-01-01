package de.pietschie.talkpuppy.dictation

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Test

class DictationSessionsTest {
    private val sent = mutableListOf<Pair<String, Map<String, Any?>>>()
    private lateinit var fromDart: (String, Map<String, Any?>) -> Unit
    private val timers = mutableListOf<Pair<Long, () -> Unit>>()
    private var ids = 0

    private val sessions = DictationSessions(
        createLine = { onMessage ->
            fromDart = onMessage
            object : DictationLine {
                override fun send(method: String, args: Map<String, Any?>) {
                    sent.add(method to args)
                }
            }
        },
        scheduler = { delayMs, action ->
            val timer = delayMs to action
            timers.add(timer)
            ({ timers.remove(timer) })
        },
        newId = { "s${++ids}" },
    )

    private class Client : DictationClient {
        val events = mutableListOf<String>()
        override fun onRecording() { events.add("recording") }
        override fun onTranscribing() { events.add("transcribing") }
        override fun onResult(text: String) { events.add("result:$text") }
        override fun onError(error: DictationError) { events.add("error:$error") }
    }

    private val client = Client()

    private fun state(id: String, state: String) =
        fromDart("sessionState", mapOf("sessionId" to id, "state" to state))

    private fun result(id: String, text: String) =
        fromDart("result", mapOf("sessionId" to id, "text" to text))

    @Test
    fun runsOneDictationFromStartToText() {
        val id = sessions.claim(client)!!
        sessions.begin(id, autoStop = true)
        state(id, "recording")
        sessions.stop(id)
        // Dart confirms the stop; the client isn't told twice.
        state(id, "transcribing")
        result(id, " Hallo ")

        assertEquals(listOf("startSession", "stopSession"), sent.map { it.first })
        assertEquals(true, sent.first().second["autoStop"])
        assertEquals(listOf("recording", "transcribing", "result:Hallo"), client.events)
        assertEquals(emptyList<Pair<Long, () -> Unit>>(), timers)
    }

    @Test
    fun refusesASecondClientUntilTheFirstIsDone() {
        val id = sessions.claim(client)!!
        val other = Client()
        assertNull(sessions.claim(other))
        sessions.cancel(id)
        assertNotNull(sessions.claim(other))
    }

    @Test
    fun ignoresLateMessagesOfACancelledSession() {
        val old = sessions.claim(client)!!
        sessions.cancel(old)
        val next = Client()
        sessions.claim(next)
        result(old, "too late")

        assertEquals(emptyList<String>(), client.events)
        assertEquals(emptyList<String>(), next.events)
    }

    @Test
    fun stopBeforeRecordingIsIgnored() {
        val id = sessions.claim(client)!!
        sessions.begin(id, autoStop = false)
        sessions.stop(id)
        assertEquals(listOf("startSession"), sent.map { it.first })
    }

    @Test
    fun aStopSaidOnceWhileStartingIsHonouredLater() {
        val id = sessions.claim(client)!!
        sessions.begin(id, autoStop = true)
        sessions.stopWhenRecording(id)
        state(id, "recording")

        assertEquals(listOf("startSession", "stopSession"), sent.map { it.first })
        assertEquals(listOf("recording", "transcribing"), client.events)
    }

    @Test
    fun givesUpWhenRecordingNeverStarts() {
        val id = sessions.claim(client)!!
        sessions.begin(id, autoStop = false)
        timers.single().second()

        assertEquals(listOf("error:STARTUP"), client.events)
        assertEquals("cancelSession", sent.last().first)
        assertNotNull(sessions.claim(client))
    }

    @Test
    fun givesUpOnATranscriptionThatNeverReturns() {
        val id = sessions.claim(client)!!
        state(id, "recording")
        sessions.stop(id)
        val (delay, fire) = timers.single()
        assertEquals(DictationSessions.TRANSCRIPTION_TIMEOUT_MS, delay)
        fire()

        assertEquals("error:TRANSCRIPTION", client.events.last())
    }

    @Test
    fun passesOnWhyDartFailed() {
        val id = sessions.claim(client)!!
        fromDart("error", mapOf("sessionId" to id, "kind" to "busy"))
        assertEquals(listOf("error:BUSY"), client.events)
    }
}
