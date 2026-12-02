// SPDX-License-Identifier: GPL-3.0-or-later

import 'package:flutter/foundation.dart';

enum CalendarOrigin {
  jalali,
  gregorian;

  String toJson() => name;

  static CalendarOrigin fromJson(String value) => switch (value) {
        'jalali' => CalendarOrigin.jalali,
        'gregorian' => CalendarOrigin.gregorian,
        _ => throw ArgumentError.value(value, 'calendar_origin', 'Unknown calendar'),
      };
}

@immutable
class JalaliDate {
  const JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  String formatIso() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is JalaliDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => formatIso();
}

@immutable
class CalendarDateValue {
  const CalendarDateValue({
    required this.isoDate,
    required this.calendarOrigin,
  });

  /// Canonical ISO-8601 proleptic Gregorian date YYYY-MM-DD.
  final String isoDate;
  final CalendarOrigin calendarOrigin;

  DateTime toDateTime() {
    final parts = isoDate.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid ISO date: $isoDate');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  Map<String, dynamic> toJson() => {
        'iso_date': isoDate,
        'calendar_origin': calendarOrigin.toJson(),
      };

  factory CalendarDateValue.fromJson(Map<String, dynamic> json) => CalendarDateValue(
        isoDate: json['iso_date'] as String,
        calendarOrigin: CalendarOrigin.fromJson(json['calendar_origin'] as String),
      );

  factory CalendarDateValue.fromDateTime(
    DateTime date, {
    required CalendarOrigin origin,
  }) {
    final normalized = DateTime(date.year, date.month, date.day);
    final iso =
        '${normalized.year.toString().padLeft(4, '0')}-${normalized.month.toString().padLeft(2, '0')}-${normalized.day.toString().padLeft(2, '0')}';
    return CalendarDateValue(isoDate: iso, calendarOrigin: origin);
  }
}

/// Official Iranian Solar Hijri (Jalali) <-> Gregorian converter.
///
/// Uses Kazimierz Borkowski's equinox-aligned break-year table covering
/// 1250-1550 SH (including exact 1403/1404 and 1408/1409 leap boundaries).
class JalaliCalendar {
  JalaliCalendar._();

  // Official Iranian Solar Hijri leap-year break table (Borkowski breaks).
  static const List<int> _breaks = [
    -61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, 1210, 1635, 2060, 2097,
    2192, 2262, 2324, 2394, 2456, 3178,
  ];

  static const List<String> persianMonthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> englishJalaliMonthNames = [
    'Farvardin',
    'Ordibehesht',
    'Khordad',
    'Tir',
    'Mordad',
    'Shahrivar',
    'Mehr',
    'Aban',
    'Azar',
    'Dey',
    'Bahman',
    'Esfand',
  ];

  static const List<String> englishGregorianMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static bool isValidJalali(int jy, int jm, int jd) {
    if (jy < 1 || jm < 1 || jm > 12 || jd < 1) return false;
    return jd <= daysInJalaliMonth(jy, jm);
  }

  static int daysInJalaliMonth(int jy, int jm) {
    if (jm <= 6) return 31;
    if (jm <= 11) return 30;
    return isJalaliLeapYear(jy) ? 30 : 29;
  }

  static bool isJalaliLeapYear(int jy) {
    return _jalCal(jy).leap == 0;
  }

  static JalaliDate fromGregorian(int gy, int gm, int gd) {
    return _d2j(_g2d(gy, gm, gd));
  }

  static JalaliDate fromDateTime(DateTime date) {
    return fromGregorian(date.year, date.month, date.day);
  }

  static DateTime toGregorian(int jy, int jm, int jd) {
    if (!isValidJalali(jy, jm, jd)) {
      throw ArgumentError('Invalid Jalali date: $jy-$jm-$jd');
    }
    final jdn = _j2d(jy, jm, jd);
    final g = _d2g(jdn);
    return DateTime(g.$1, g.$2, g.$3);
  }

  static String formatForLocale(
    CalendarDateValue value, {
    required CalendarOrigin displayCalendar,
    required bool isPersianLocale,
  }) {
    final dt = value.toDateTime();
    String formatted;
    if (displayCalendar == CalendarOrigin.jalali) {
      final j = fromDateTime(dt);
      if (isPersianLocale) {
        formatted = '${j.day} ${persianMonthNames[j.month - 1]} ${j.year}';
      } else {
        formatted = '${englishJalaliMonthNames[j.month - 1]} ${j.day}, ${j.year} SH';
      }
    } else {
      if (isPersianLocale) {
        formatted =
            '${dt.year.toString().padLeft(4, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.day.toString().padLeft(2, '0')}';
      } else {
        formatted = '${englishGregorianMonths[dt.month - 1]} ${dt.day}, ${dt.year}';
      }
    }
    return isPersianLocale ? toPersianDigits(formatted) : formatted;
  }

  static String formatNumeric(
    CalendarDateValue value, {
    required CalendarOrigin displayCalendar,
    required bool usePersianDigits,
  }) {
    final dt = value.toDateTime();
    final raw = displayCalendar == CalendarOrigin.jalali
        ? () {
            final j = fromDateTime(dt);
            return '${j.year.toString().padLeft(4, '0')}/${j.month.toString().padLeft(2, '0')}/${j.day.toString().padLeft(2, '0')}';
          }()
        : '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    return usePersianDigits ? toPersianDigits(raw) : raw;
  }

  static String toPersianDigits(String input) {
    const latin = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final ch = String.fromCharCode(rune);
      final idx = latin.indexOf(ch);
      buffer.write(idx >= 0 ? persian[idx] : ch);
    }
    return buffer.toString();
  }

  static ({int leap, int gy, int march}) _jalCal(int jy) {
    final bl = _breaks.length;
    final gy = jy + 621;
    var leapJ = -14;
    var jp = _breaks[0];
    if (jy < jp || jy >= _breaks[bl - 1]) {
      throw RangeError('Jalali year $jy out of supported range');
    }
    var jump = 0;
    for (var i = 1; i < bl; i++) {
      final jm = _breaks[i];
      jump = jm - jp;
      if (jy < jm) break;
      leapJ = leapJ + (jump ~/ 33) * 8 + (jump % 33) ~/ 4;
      jp = jm;
    }
    var n = jy - jp;
    leapJ = leapJ + (n ~/ 33) * 8 + ((n % 33) + 3) ~/ 4;
    if ((jump % 33) == 4 && (jump - n) == 4) {
      leapJ += 1;
    }
    final leapG = (gy ~/ 4) - (((gy ~/ 100) + 1) * 3) ~/ 4 - 150;
    final march = 20 + leapJ - leapG;
    if ((jump - n) < 6) {
      n = n - jump + ((jump + 4) ~/ 33) * 33;
    }
    var leap = (((n + 1) % 33) - 1) % 4;
    if (leap == -1) leap = 4;
    return (leap: leap, gy: gy, march: march);
  }

  static int _j2d(int jy, int jm, int jd) {
    final r = _jalCal(jy);
    return _g2d(r.gy, 3, r.march) + (jm - 1) * 31 - (jm ~/ 7) * (jm - 7) + jd - 1;
  }

  static JalaliDate _d2j(int jdn) {
    final g = _d2g(jdn);
    var jy = g.$1 - 621;
    final r = _jalCal(jy);
    final jdn1f = _g2d(g.$1, 3, r.march);
    var k = jdn - jdn1f;
    if (k >= 0) {
      if (k <= 185) {
        final jm = 1 + (k ~/ 31);
        final jd = (k % 31) + 1;
        return JalaliDate(jy, jm, jd);
      } else {
        k -= 186;
      }
    } else {
      jy -= 1;
      k += 179;
      if (r.leap == 1) k += 1;
    }
    final jm = 7 + (k ~/ 30);
    final jd = (k % 30) + 1;
    return JalaliDate(jy, jm, jd);
  }

  static int _g2d(int gy, int gm, int gd) {
    var d = ((gy + ((gm - 8) ~/ 6) + 100100) * 1461) ~/ 4 +
        (153 * ((gm + 9) % 12) + 2) ~/ 5 +
        gd -
        34840408;
    d = d - (((gy + 100100 + ((gm - 8) ~/ 6)) ~/ 100) * 3) ~/ 4 + 752;
    return d;
  }

  static (int, int, int) _d2g(int jdn) {
    var j = 4 * jdn + 139361631;
    j = j + ((((4 * jdn + 183187720) ~/ 146097) * 3) ~/ 4) * 4 - 3908;
    final i = ((j % 1461) ~/ 4) * 5 + 308;
    final gd = ((i % 153) ~/ 5) + 1;
    final gm = ((i ~/ 153) % 12) + 1;
    final gy = (j ~/ 1461) - 100100 + ((8 - gm) ~/ 6);
    return (gy, gm, gd);
  }
}
