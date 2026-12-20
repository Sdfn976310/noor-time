import 'package:flutter/material.dart';

const green = Color(0xFF0B3D2E);
const card = Color(0xFF14513E);
const gold = Color(0xFFD4AF37);

final lang = ValueNotifier<String>('bn');

const _s = {
  'bn': {
    'app': 'নূর টাইম', 'pick': 'আপনার এলাকা বেছে নিন', 'country': 'দেশ',
    'city': 'শহর / জেলা', 'area': 'থানা / এলাকা (ঐচ্ছিক)', 'name': 'আপনার নাম',
    'start': 'শুরু করুন', 'Fajr': 'ফজর', 'Sunrise': 'সূর্যোদয়', 'Dhuhr': 'যোহর',
    'Asr': 'আসর', 'Maghrib': 'মাগরিব', 'Isha': 'ইশা', 'nextIn': 'পরবর্তী নামাজ বাকি',
    'home': 'হোম', 'prayer': 'নামাজ', 'settings': 'সেটিংস', 'quran': 'কোরআন',
    'azkar': 'আজকার', 'qibla': 'কিবলা', 'tasbih': 'তসবিহ',
    'tapMore': 'সব ওয়াক্ত দেখতে চাপ দিন', 'change': 'এলাকা বদলান',
    'language': 'ভাষা', 'adhan': 'আজান বাজান', 'timeNow': 'নামাজের সময় হয়েছে',
    'retry': 'আবার চেষ্টা করুন', 'error': 'সময় আনা যায়নি। ইন্টারনেট দেখুন।',
    'needed': 'দেশ, শহর আর নাম দিন', 'hello': 'আসসালামু আলাইকুম',
    'reset': 'শূন্য করুন', 'target': 'লক্ষ্য', 'compassNA': 'এই ফোনে কম্পাস নেই। কিবলার দিক:',
    'search': 'খুঁজুন', 'ayahs': 'আয়াত',
  },
  'en': {
    'app': 'Noor Time', 'pick': 'Choose your place', 'country': 'Country',
    'city': 'City / District', 'area': 'Thana / Area (optional)', 'name': 'Your name',
    'start': 'Start', 'Fajr': 'Fajr', 'Sunrise': 'Sunrise', 'Dhuhr': 'Dhuhr',
    'Asr': 'Asr', 'Maghrib': 'Maghrib', 'Isha': 'Isha', 'nextIn': 'Next prayer in',
    'home': 'Home', 'prayer': 'Prayer', 'settings': 'Settings', 'quran': 'Quran',
    'azkar': 'Azkar', 'qibla': 'Qibla', 'tasbih': 'Tasbih',
    'tapMore': 'Tap to view more prayer times', 'change': 'Change place',
    'language': 'Language', 'adhan': 'Play adhan', 'timeNow': 'It is time for prayer',
    'retry': 'Retry', 'error': 'Could not load times. Check internet.',
    'needed': 'Enter country, city and name', 'hello': 'Assalamu Alaikum',
    'reset': 'Reset', 'target': 'Target', 'compassNA': 'No compass on this phone. Qibla bearing:',
    'search': 'Search', 'ayahs': 'ayahs',
  },
  'ar': {
    'app': 'نور تايم', 'pick': 'اختر موقعك', 'country': 'الدولة',
    'city': 'المدينة / المحافظة', 'area': 'المنطقة (اختياري)', 'name': 'اسمك',
    'start': 'ابدأ', 'Fajr': 'الفجر', 'Sunrise': 'الشروق', 'Dhuhr': 'الظهر',
    'Asr': 'العصر', 'Maghrib': 'المغرب', 'Isha': 'العشاء', 'nextIn': 'الصلاة القادمة بعد',
    'home': 'الرئيسية', 'prayer': 'الصلاة', 'settings': 'الإعدادات', 'quran': 'القرآن',
    'azkar': 'الأذكار', 'qibla': 'القبلة', 'tasbih': 'التسبيح',
    'tapMore': 'اضغط لعرض كل الأوقات', 'change': 'تغيير الموقع',
    'language': 'اللغة', 'adhan': 'تشغيل الأذان', 'timeNow': 'حان وقت الصلاة',
    'retry': 'أعد المحاولة', 'error': 'تعذر تحميل الأوقات. تحقق من الإنترنت.',
    'needed': 'أدخل الدولة والمدينة والاسم', 'hello': 'السلام عليكم',
    'reset': 'إعادة', 'target': 'الهدف', 'compassNA': 'لا توجد بوصلة. اتجاه القبلة:',
    'search': 'بحث', 'ayahs': 'آية',
  },
};

String t(String k) => _s[lang.value]![k] ?? _s['en']![k] ?? k;

/// [method, school] for the Aladhan API by country name.
List<int> methodFor(String country) {
  const hanafi = ['Bangladesh', 'India', 'Pakistan', 'Afghanistan'];
  if (hanafi.contains(country)) return [1, 1]; // Karachi, Hanafi Asr
  if (country == 'Saudi Arabia') return [4, 0]; // Umm al-Qura
  if (country == 'Egypt') return [5, 0];
  if (country == 'Turkey') return [13, 0];
  return [3, 0]; // Muslim World League
}

String two(int n) => n.toString().padLeft(2, '0');

String fmt12(int h24, int min) {
  final ap = h24 >= 12 ? 'PM' : 'AM';
  final h = h24 % 12 == 0 ? 12 : h24 % 12;
  return '$h:${two(min)} $ap';
}

String fmtHm(String hhmm) {
  final p = hhmm.split(':');
  return fmt12(int.parse(p[0]), int.parse(p[1]));
}

String fmtDur(Duration d) => '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
