import '../../utils/calendar_date.dart';

/// What a document's preview panel shows: its number (the screen title),
/// the amount, the date line and who it is for.
typedef DocumentPreviewSummary = ({
  String number,
  int amountMinor,
  String currencyCode,
  CalendarDate date,
  String? party,
});
