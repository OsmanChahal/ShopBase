import 'app_error.dart';

/// User-facing text for a caught error: an [AppError] in the app's language,
/// otherwise its `toString()` with every `"Exception: "` prefix removed.
String errorText(Object error) {
  if (error is AppError) return error.text(currentAppLocalizations());
  return error.toString().replaceAll('Exception: ', '');
}
