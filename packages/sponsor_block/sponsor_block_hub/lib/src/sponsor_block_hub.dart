import 'package:flutter/foundation.dart';
import 'package:sponsor_block_driver/src/sponsor_block_api_driver.dart';
import 'package:sponsor_block_protocol/sponsor_block_protocol.dart';

class SponsorBlockHub {
  final SponsorBlockApiDriver _apiDriver = SponsorBlockApiDriver();
  final Set<String> enabledCategories = {'sponsor', 'selfpromo', 'interaction', 'intro', 'outro'};

  Future<List<SponsorSegmentEntity>> getFilteredSegments(String videoId) async {
    try {
      final segments = await _apiDriver.getSegments(videoId);
      return segments.where((seg) => enabledCategories.contains(seg.category)).toList();
    } catch (e) {
      debugPrint('SponsorBlock Hub error: $e');
      return [];
    }
  }

  void toggleCategory(String category, bool enabled) {
    if (enabled) {
      enabledCategories.add(category);
    } else {
      enabledCategories.remove(category);
    }
  }
}
