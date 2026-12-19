import 'dart:convert';
import 'package:isar_community/isar.dart';

part 'source_match_entity.g.dart';

@collection
class SourceMatchEntity {
  Id id = Isar.autoIncrement;

  @Index(
    composite: [CompositeIndex('mediaType', type: IndexType.hash)],
    unique: true,
    replace: true,
  )
  late String entityId;

  late String mediaType; // 'audio' | 'video' | 'comic' | 'paper' | 'novel'
  late String sourceType; // 'piped' | 'youtube' | 'bilibili' etc.
  late String sourceInfoJson; // Candidates & Stream Manifest serialized JSON
  late DateTime updatedAt;

  @ignore
  Map<String, dynamic> get sourceInfoMap {
    if (sourceInfoJson.isEmpty) return {};
    try {
      return json.decode(sourceInfoJson) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  void setSourceInfoMap(Map<String, dynamic> map) {
    sourceInfoJson = json.encode(map);
  }
}
