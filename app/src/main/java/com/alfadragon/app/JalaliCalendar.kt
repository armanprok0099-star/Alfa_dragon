package com.alfadragon.app

import java.time.LocalDate

object JalaliCalendar {
    fun fromGregorian(date: LocalDate): String {
        val gy = date.year
        val gm = date.monthValue
        val gd = date.dayOfMonth
        val gdm = intArrayOf(0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334)
        val gy2 = if (gm > 2) gy + 1 else gy
        var days = 355666 + 365 * gy + (gy2 + 3) / 4 - (gy2 + 99) / 100 + (gy2 + 399) / 400 + gd + gdm[gm - 1]
        var jy = -1595 + 33 * (days / 12053)
        days %= 12053
        jy += 4 * (days / 1461)
        days %= 1461
        if (days > 365) {
            jy += (days - 1) / 365
            days = (days - 1) % 365
        }
        val jm = if (days < 186) 1 + days / 31 else 7 + (days - 186) / 30
        val jd = 1 + if (days < 186) days % 31 else (days - 186) % 30
        return "%04d/%02d/%02d".format(jy, jm, jd)
    }

    fun toGregorian(jalali: String): LocalDate {
        val normalized = jalali.trim().replace('٫', '/').replace('-', '/')
            .replace('۰','0').replace('۱','1').replace('۲','2').replace('۳','3').replace('۴','4')
            .replace('۵','5').replace('۶','6').replace('۷','7').replace('۸','8').replace('۹','9')
            .replace('٠','0').replace('١','1').replace('٢','2').replace('٣','3').replace('٤','4')
            .replace('٥','5').replace('٦','6').replace('٧','7').replace('٨','8').replace('٩','9')
        val parts = normalized.split('/')
        require(parts.size == 3) { "تاریخ را به شکل سال/ماه/روز شمسی وارد کن." }
        val jy = parts[0].toInt()
        val jm = parts[1].toInt()
        val jd = parts[2].toInt()
        require(jm in 1..12 && jd in 1..if (jm <= 6) 31 else if (jm <= 11) 30 else 30) { "تاریخ شمسی معتبر نیست." }
        val jy2 = jy + 1595
        var days = -355668 + 365 * jy2 + (jy2 / 33) * 8 + ((jy2 % 33 + 3) / 4) + jd
        days += if (jm <= 6) (jm - 1) * 31 else 186 + (jm - 7) * 30
        var gy = 400 * (days / 146097)
        days %= 146097
        if (days > 36524) {
            gy += 100 * ((days - 1) / 36524)
            days = (days - 1) % 36524
            if (days >= 365) days++
        }
        gy += 4 * (days / 1461)
        days %= 1461
        if (days > 365) {
            gy += (days - 1) / 365
            days = (days - 1) % 365
        }
        var gd = days + 1
        val leap = (gy % 4 == 0 && gy % 100 != 0) || gy % 400 == 0
        val monthDays = intArrayOf(31, if (leap) 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
        var gm = 0
        while (gm < 12 && gd > monthDays[gm]) {
            gd -= monthDays[gm]
            gm++
        }
        require(gm < 12) { "تاریخ شمسی معتبر نیست." }
        val result = LocalDate.of(gy, gm + 1, gd)
        val expected = "%04d/%02d/%02d".format(jy, jm, jd)
        require(fromGregorian(result) == expected) { "تاریخ شمسی معتبر نیست یا روز پایانی اسفند در این سال وجود ندارد." }
        return result
    }

    fun addDays(jalali: String, days: Long): String = fromGregorian(toGregorian(jalali).plusDays(days))
}
