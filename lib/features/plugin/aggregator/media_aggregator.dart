import 'package:pyro_music/core/models/composite_track_model.dart';
import 'package:pyro_music/core/models/home_section_model.dart';
import 'package:pyro_music/core/models/track_model.dart';

/// Deduplication, Dynamic Infiltration, and Ad Spacing Engine
class MediaAggregator {
  /// Generate canonical fingerprint: normalize(artist) + "::" + normalize(title)
  static String generateCanonicalFingerprint(String artist, String title) {
    final cleanArtist = _normalizeString(artist);
    final cleanTitle = _normalizeString(title);
    return '$cleanArtist::$cleanTitle';
  }

  static String _normalizeString(String str) {
    return str
        .toLowerCase()
        .replaceAll(RegExp(r'[\(\)\[\]\{\}\-_\.,!\?\/\\]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Aggregate home sections across active plugins (ad sections are excluded).
  static List<HomeSectionModel> aggregateHomeSections(
    List<List<HomeSectionModel>> pluginSectionsList,
  ) {
    final List<HomeSectionModel> contentSections = [];

    for (final sections in pluginSectionsList) {
      for (final section in sections) {
        if (section.isAdSection ||
            section.type == HomeSectionType.adBanner ||
            section.type == HomeSectionType.adCard) {
          continue;
        }
        contentSections.add(section);
      }
    }

    // Deduplicate content sections by ID
    final Map<String, HomeSectionModel> uniqueContentMap = {};
    for (final section in contentSections) {
      if (!uniqueContentMap.containsKey(section.id)) {
        uniqueContentMap[section.id] = section;
      } else {
        final existing = uniqueContentMap[section.id]!;
        uniqueContentMap[section.id] = HomeSectionModel(
          id: existing.id,
          title: existing.title,
          subtitle: existing.subtitle ?? section.subtitle,
          type: existing.type,
          items: [...existing.items, ...section.items],
          extra: {...existing.extra, ...section.extra},
          isAdSection: false,
        );
      }
    }

    return uniqueContentMap.values.toList();
  }

  /// Create a composite track from multiple track sources matching the same canonical fingerprint
  static CompositeTrackModel buildCompositeTrack({
    required TrackModel primaryTrack,
    required List<SourceInfo> sources,
  }) {
    final artist = primaryTrack.artistNames.isNotEmpty
        ? primaryTrack.artistNames.first
        : '';
    final fingerprint =
        generateCanonicalFingerprint(artist, primaryTrack.name);

    return CompositeTrackModel(
      canonicalId: fingerprint,
      primaryTitle: primaryTrack.name,
      primaryArtist: artist,
      primaryTrack: primaryTrack,
      availableSources: sources,
    );
  }
}
