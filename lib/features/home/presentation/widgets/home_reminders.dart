class HomeReminder {
  const HomeReminder({
    required this.category,
    required this.text,
    this.source,
    this.sourceUrl,
    this.extraSeconds = 0,
  });

  final String category;
  final String text;
  final String? source;
  final String? sourceUrl;
  final int extraSeconds;

  Duration get readingTime {
    final words = text.trim().split(RegExp(r'\s+')).length;
    final seconds = (3 + words / 1.8 + extraSeconds).ceil().clamp(7, 16);
    return Duration(seconds: seconds);
  }
}

const homeReminders = [
  HomeReminder(
    category: 'من القرآن',
    text: '﴿إِنَّمَا يَعْمُرُ مَسَاجِدَ اللَّهِ مَنْ آمَنَ بِاللَّهِ وَالْيَوْمِ الْآخِرِ …﴾',
    source: 'مقتطف من سورة التوبة، الآية ١٨',
    sourceUrl: 'https://quran.com/9/18',
    extraSeconds: 2,
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'الإبلاغ المبكر عن تسرب المياه يساعد على إصلاحه قبل أن يمتد أثره إلى مرافق المسجد.',
  ),
  HomeReminder(
    category: 'حديث',
    text:
        '«مَنْ بَنَى مَسْجِدًا […] بَنَى اللَّهُ لَهُ مِثْلَهُ فِي الْجَنَّةِ»',
    source: 'مقتطف من صحيح البخاري، ٤٥٠',
    sourceUrl: 'https://sunnah.com/bukhari:450',
    extraSeconds: 1,
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'ترك الممرات خالية يسهّل دخول كبار السن ومستخدمي الكراسي المتحركة.',
  ),
  HomeReminder(
    category: 'ذكر',
    text: 'سُبْحَانَ اللَّهِ الْعَظِيمِ، سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
    source: 'صحيح البخاري، ٦٤٠٦',
    sourceUrl: 'https://sunnah.com/bukhari:6406',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'ضع الحذاء في المكان المخصص له ليبقى مدخل المسجد سالكاً ونظيفاً.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'أغلق صنبور الماء بإحكام بعد الوضوء، وأبلغ عن أي تسرب تلاحظه.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'أعد المصحف إلى مكانه بعد القراءة ليجده من يأتي بعدك بسهولة.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'تأكد من خلو مدخل المسجد ومخارجه من العوائق، وأبلغ المشرف إن وجدت عائقاً.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'إبلاغ المشرف عن الإضاءة المعطلة يساعد على صيانة الممرات قبل وقت الصلاة.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'أبقِ فرش المسجد جافاً، وأبلغ المشرف إذا لاحظت بللاً أو تسرباً.',
  ),
  HomeReminder(
    category: 'العناية بالمساجد',
    text: 'حافظ على نظافة دورات المياه، واتركها كما تحب أن تجدها.',
  ),
];
