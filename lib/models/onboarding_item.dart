class OnboardingItem {
  final String title;
  final String description;
  final String type; // 'wallet' | 'budget' | 'goals'

  const OnboardingItem({
    required this.title,
    required this.description,
    required this.type,
  });
}
