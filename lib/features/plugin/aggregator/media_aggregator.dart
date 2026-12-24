import 'package:pyro_music/core/models/ad_media_model.dart';
import 'package:pyro_music/core/models/composite_track_model.dart';
import 'package:pyro_music/core/models/home_section_model.dart';
import 'package:pyro_music/core/models/media_model.dart';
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

  /// Aggregate home sections with subtle native in-stream ad mixing.
  ///
  /// Standalone ad sections are never emitted. Native [AdMediaModel] items
  /// are woven into non-empty content sections while respecting
  /// [maxAdItemInterval] and never placing an ad at index 0.
  static List<HomeSectionModel> aggregateHomeSections(
    List<List<HomeSectionModel>> pluginSectionsList, {
    int maxAdItemInterval = 6,
  }) {
    final List<HomeSectionModel> contentSections = [];
    final List<AdMediaModel> adPool = [];

    for (final sections in pluginSectionsList) {
      for (final section in sections) {
        if (section.isAdSection ||
            section.type == HomeSectionType.adBanner ||
            section.type == HomeSectionType.adCard) {
          adPool.addAll(section.items.whereType<AdMediaModel>());
        } else {
          contentSections.add(section);
        }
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

    if (adPool.isEmpty || maxAdItemInterval <= 0) {
      return uniqueContentMap.values.toList();
    }

    final List<HomeSectionModel> finalSections = [];
    final List<AdMediaModel> remainingAds = List.from(adPool);
    int itemsSinceLastAd = 0;

    for (final section in uniqueContentMap.values) {
      if (section.items.isEmpty || remainingAds.isEmpty) {
        finalSections.add(section);
        continue;
      }

      if (section.items.length >= 2 &&
          itemsSinceLastAd + section.items.length >= maxAdItemInterval) {
        final ad = _pickAdForSection(remainingAds, section.type);
        final List<MediaModel> mixedItems = List.from(section.items);

        // Compute natural position respecting interval, clamped to never be index 0.
        final desiredOffset = maxAdItemInterval - itemsSinceLastAd;
        final insertPos = desiredOffset.clamp(1, mixedItems.length);
        mixedItems.insert(insertPos, ad);

        itemsSinceLastAd = mixedItems.length - 1 - insertPos;

        finalSections.add(HomeSectionModel(
          id: section.id,
          title: section.title,
          subtitle: section.subtitle,
          type: section.type,
          items: mixedItems,
          extra: section.extra,
          isAdSection: false,
        ));
      } else {
        itemsSinceLastAd += section.items.length;
        finalSections.add(section);
      }
    }

    return finalSections;
  }

  static AdMediaModel _pickAdForSection(
    List<AdMediaModel> remainingAds,
    HomeSectionType sectionType,
  ) {
    final preferredShape = sectionType == HomeSectionType.trackList
        ? AdCardShape.tile
        : AdCardShape.square;
    final matchIndex =
        remainingAds.indexWhere((ad) => ad.cardShape == preferredShape);
    if (matchIndex != -1) {
      return remainingAds.removeAt(matchIndex);
    }
    return remainingAds.removeAt(0);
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
