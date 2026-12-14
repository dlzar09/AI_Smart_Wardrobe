import '../../../../core/constants/app_assets.dart';

/// What an outfit is for. [formality] runs from 1 (gym) to 5 (black tie).
enum Occasion {
  casualOuting('Casual outing', AppIcons.coffee, 2),
  dateNight('Date night', AppIcons.wine, 3.5),
  businessMeeting('Business meeting', AppIcons.briefcase, 4),
  wedding('Wedding', AppIcons.gem, 4.5),
  university('University', AppIcons.graduation, 2),
  dinner('Dinner', AppIcons.utensils, 3.2),
  party('Party', AppIcons.party, 3.8),
  everyday('Everyday', AppIcons.sun, 2.3),
  somethingElse('Something else', AppIcons.more, 2.8);

  const Occasion(this.label, this.icon, this.formality);

  final String label;
  final AppIcons icon;
  final double formality;

  /// Occasions that need dressy shoes (heels, loafers…).
  bool get needsDressyShoes => formality >= 4.2;

  /// "date night", "business meeting" for sentences.
  String get lower => label.toLowerCase();
}

/// Dress codes for planner events, with the formality they imply.
enum DressCode {
  casual('Casual', 2),
  smartCasual('Smart casual', 3),
  business('Business', 4),
  cocktail('Cocktail', 4.3),
  blackTie('Black tie', 5),
  notSure('Not sure', 0);

  const DressCode(this.label, this.formality);

  final String label;

  /// 0 = use the occasion's own formality.
  final double formality;
}
