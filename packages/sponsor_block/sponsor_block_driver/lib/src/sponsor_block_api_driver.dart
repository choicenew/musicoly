import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sponsor_block_protocol/sponsor_block_protocol.dart';

class SponsorBlockApiDriver {
  final Dio _dio = Dio();

  Future<List<SponsorSegmentEntity>> getSegments(String videoId) async {
    try {
      final response = await _dio.get(
        'https://sponsor.ajousey.app/api/skipSegments',
        queryParameters: {
          'videoID': videoId,
          'categories': jsonEncode(['sponsor', 'selfpromo', 'interaction', 'intro', 'outro']),
        },
      );

      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List).map((item) {
          final segment = item['segment'] as List?;
          final category = item['category'] as String? ?? 'sponsor';
          if (segment != null && segment.length >= 2) {
            final start = (segment[0] as num).toDouble();
            final end = (segment[1] as num).toDouble();
            return SponsorSegmentEntity(
              category: category,
              startTime: Duration(milliseconds: (start * 1000).toInt()),
              endTime: Duration(milliseconds: (end * 1000).toInt()),
            );
          }
          return null;
        }).whereType<SponsorSegmentEntity>().toList();
      }
    } catch (e) {
      debugPrint('Error fetching SponsorBlock segments: $e');
    }
    return [];
  }
}
