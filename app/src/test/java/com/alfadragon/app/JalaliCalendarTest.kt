package com.alfadragon.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertThrows
import org.junit.Test
import java.time.LocalDate

class JalaliCalendarTest {
    @Test
    fun convertsTehranDateToJalali() {
        assertEquals("1405/10/07", JalaliCalendar.fromGregorian(LocalDate.of(2026, 12, 28)))
        assertEquals("1405/01/01", JalaliCalendar.fromGregorian(LocalDate.of(2026, 3, 21)))
    }

    @Test
    fun parsesPersianDigitsAndRoundTrips() {
        assertEquals(LocalDate.of(2026, 12, 28), JalaliCalendar.toGregorian("۱۴۰۵/۱۰/۰۷"))
        assertEquals("1405/10/08", JalaliCalendar.addDays("1405/10/07", 1))
    }

    @Test
    fun rejectsNonexistentEsfandThirty() {
        assertThrows(IllegalArgumentException::class.java) {
            JalaliCalendar.toGregorian("1405/12/30")
        }
    }
}
