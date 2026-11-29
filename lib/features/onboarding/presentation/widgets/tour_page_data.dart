/// One slide of the onboarding tour.
class TourPageData {
  const TourPageData({
    required this.image,
    required this.title,
    required this.body,
  });

  /// Asset path from `AppImages`.
  final String image;
  final String title;
  final String body;
}
