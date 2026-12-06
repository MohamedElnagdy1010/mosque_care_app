import 'package:dio/dio.dart';

String inventoryReadError(Object error) {
  if (error is DioException) {
    return switch (error.response?.statusCode) {
      401 => 'انتهت جلسة الدخول. يرجى تسجيل الدخول مجددًا.',
      403 || 404 => 'التوثيق المطلوب غير متاح لحسابك.',
      _ => 'تعذر تحميل التوثيقات. تحقق من الاتصال وحاول مرة أخرى.',
    };
  }
  if (error is FormatException) return 'تعذر قراءة بيانات التوثيق.';
  return 'حدث خطأ أثناء تحميل التوثيقات.';
}
