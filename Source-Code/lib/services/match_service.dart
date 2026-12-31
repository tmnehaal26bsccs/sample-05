import '../models/models.dart';

class SitMatch {
  final SitRequest request;
  final Home home;
  final int score;
  final List<String> reasons;

  const SitMatch({
    required this.request,
    required this.home,
    required this.score,
    required this.reasons,
  });
}

/// Transparent rule-based matcher ranking open sits by availability,
/// approximate location, and care experience. Leaves the final choice to users.
abstract final class MatchService {
  static List<SitMatch> rankOpenSits({
    required List<SitRequest> requests,
    required List<Home> homes,
    required String sitterNeighbourhood,
    required String sitterExperience,
    required List<String> sitterSkills,
    String areaFilter = '',
    String careFilter = '',
    String experienceFilter = '',
    DateTime? preferredStart,
  }) {
    final homeById = {for (final h in homes) h.id: h};
    final areaQuery = areaFilter.trim().toLowerCase();
    final careQuery = careFilter.trim().toLowerCase();
    final expQuery = experienceFilter.trim().toLowerCase();
    final sitterArea = sitterNeighbourhood.trim().toLowerCase();
    final sitterExp = sitterExperience.trim().toLowerCase();
    final lowerSkills = sitterSkills.map((s) => s.trim().toLowerCase()).toSet();

    final matches = <SitMatch>[];
    for (final req in requests) {
      if (req.status != SitRequestStatus.open) continue;
      final home = homeById[req.homeId];
      if (home == null) continue;

      final publicHome = home.toPublicView();
      final combinedCare = [
        ...publicHome.plantSummary,
        ...publicHome.petSummary,
        ...req.responsibilities,
      ].join(' ').toLowerCase();

      if (areaQuery.isNotEmpty &&
          !publicHome.neighbourhood.toLowerCase().contains(areaQuery)) {
        continue;
      }
      if (careQuery.isNotEmpty && !combinedCare.contains(careQuery)) {
        continue;
      }
      if (expQuery.isNotEmpty &&
          !sitterExp.contains(expQuery) &&
          !combinedCare.contains(expQuery)) {
        continue;
      }
      if (preferredStart != null && req.endDate.isBefore(preferredStart)) {
        continue;
      }

      var score = 0;
      final reasons = <String>[];

      // 1. Approximate location
      if (sitterArea.isNotEmpty &&
          publicHome.neighbourhood.toLowerCase().contains(sitterArea)) {
        score += 40;
        reasons.add('Same approximate area (${publicHome.neighbourhood})');
      } else {
        score += 10;
        reasons.add('Nearby area: ${publicHome.neighbourhood}');
      }

      // 2. Availability
      if (preferredStart == null || !req.startDate.isBefore(preferredStart)) {
        score += 35;
        reasons.add('Dates align with your availability');
      } else {
        score += 15;
        reasons.add('Partially overlaps your preferred dates');
      }

      // 3. Experience & care skills
      final matchedSkills = lowerSkills
          .where((s) => s.isNotEmpty && combinedCare.contains(s))
          .toList();
      if (matchedSkills.isNotEmpty) {
        score += 25;
        reasons.add('Skill match: ${matchedSkills.join(', ')}');
      } else if (sitterExp.isNotEmpty) {
        score += 15;
        reasons.add('General sitting experience listed on profile');
      } else {
        score += 5;
        reasons.add('Open to review tasks before applying');
      }

      matches.add(
        SitMatch(
          request: req,
          home: publicHome,
          score: score.clamp(0, 100),
          reasons: reasons,
        ),
      );
    }

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }
}
