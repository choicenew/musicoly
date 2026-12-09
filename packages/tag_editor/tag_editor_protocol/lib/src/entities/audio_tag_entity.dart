import 'package:flutter/foundation.dart';

@immutable
class AudioTagEntity {
  final String title;
  final String artist;
  final String album;
  final int year;
  final String genre;
  final int? trackNumber;
  final int? discNumber;
  final String? lyrics;
  final String? comment;
  final String? artworkPath;

  const AudioTagEntity({
    required this.title,
    required this.artist,
    required this.album,
    required this.year,
    required this.genre,
    this.trackNumber,
    this.discNumber,
    this.lyrics,
    this.comment,
    this.artworkPath,
  });

  AudioTagEntity copyWith({
    String? title,
    String? artist,
    String? album,
    int? year,
    String? genre,
    int? trackNumber,
    int? discNumber,
    String? lyrics,
    String? comment,
    String? artworkPath,
  }) {
    return AudioTagEntity(
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      year: year ?? this.year,
      genre: genre ?? this.genre,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      lyrics: lyrics ?? this.lyrics,
      comment: comment ?? this.comment,
      artworkPath: artworkPath ?? this.artworkPath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'artist': artist,
      'album': album,
      'year': year,
      'genre': genre,
      'trackNumber': trackNumber,
      'discNumber': discNumber,
      'lyrics': lyrics,
      'comment': comment,
      'artworkPath': artworkPath,
    };
  }

  factory AudioTagEntity.fromMap(Map<String, dynamic> map) {
    return AudioTagEntity(
      title: map['title'] as String? ?? '',
      artist: map['artist'] as String? ?? '',
      album: map['album'] as String? ?? '',
      year: map['year'] as int? ?? 0,
      genre: map['genre'] as String? ?? '',
      trackNumber: map['trackNumber'] as int?,
      discNumber: map['discNumber'] as int?,
      lyrics: map['lyrics'] as String?,
      comment: map['comment'] as String?,
      artworkPath: map['artworkPath'] as String?,
    );
  }
}
