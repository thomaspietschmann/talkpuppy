package de.pietschie.talkpuppy.ime

import android.text.InputType
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class ImeRulesTest {
    private fun field(inputType: Int) = ImeRules.Field("app", 1, inputType)

    private val text = InputType.TYPE_CLASS_TEXT
    private val password = text or InputType.TYPE_TEXT_VARIATION_PASSWORD
    private val pin = InputType.TYPE_CLASS_NUMBER or InputType.TYPE_NUMBER_VARIATION_PASSWORD

    @Test
    fun aRestartedInputIsNotCertainlyTheSameField() {
        val before = field(text).copy(visit = 1)
        val after = before.copy(visit = 2)
        // Worth recording on, but not safe to type into.
        assertTrue(after.looksLike(before))
        assertFalse(after == before)
        assertFalse(after.copy(hint = "Password").looksLike(before))
    }

    @Test
    fun recordsByItselfOnlyOnArrival() {
        val arrival = ImeRules.Arrival()
        assertTrue(arrival.autoStarts(field(text)))
        assertFalse(arrival.autoStarts(field(text)))
        arrival.left()
        assertTrue(arrival.autoStarts(field(text)))
    }

    @Test
    fun neverByItselfInPasswordFields() {
        assertFalse(ImeRules.Arrival().autoStarts(field(password)))
        assertFalse(ImeRules.Arrival().autoStarts(field(pin)))
    }

    @Test
    fun arrivingAtAPasswordFieldUsesUpTheAutoStart() {
        val arrival = ImeRules.Arrival()
        arrival.autoStarts(field(password))
        assertFalse(arrival.autoStarts(field(text)))
    }
}
