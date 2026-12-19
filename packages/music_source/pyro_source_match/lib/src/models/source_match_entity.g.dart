// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'source_match_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSourceMatchEntityCollection on Isar {
  IsarCollection<SourceMatchEntity> get sourceMatchEntitys => this.collection();
}

const SourceMatchEntitySchema = CollectionSchema(
  name: r'SourceMatchEntity',
  id: -3386563803128621668,
  properties: {
    r'entityId': PropertySchema(
      id: 0,
      name: r'entityId',
      type: IsarType.string,
    ),
    r'mediaType': PropertySchema(
      id: 1,
      name: r'mediaType',
      type: IsarType.string,
    ),
    r'sourceInfoJson': PropertySchema(
      id: 2,
      name: r'sourceInfoJson',
      type: IsarType.string,
    ),
    r'sourceType': PropertySchema(
      id: 3,
      name: r'sourceType',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 4,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _sourceMatchEntityEstimateSize,
  serialize: _sourceMatchEntitySerialize,
  deserialize: _sourceMatchEntityDeserialize,
  deserializeProp: _sourceMatchEntityDeserializeProp,
  idName: r'id',
  indexes: {
    r'entityId_mediaType': IndexSchema(
      id: 8585553686378035915,
      name: r'entityId_mediaType',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'entityId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'mediaType',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _sourceMatchEntityGetId,
  getLinks: _sourceMatchEntityGetLinks,
  attach: _sourceMatchEntityAttach,
  version: '3.4.1',
);

int _sourceMatchEntityEstimateSize(
  SourceMatchEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.entityId.length * 3;
  bytesCount += 3 + object.mediaType.length * 3;
  bytesCount += 3 + object.sourceInfoJson.length * 3;
  bytesCount += 3 + object.sourceType.length * 3;
  return bytesCount;
}

void _sourceMatchEntitySerialize(
  SourceMatchEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.entityId);
  writer.writeString(offsets[1], object.mediaType);
  writer.writeString(offsets[2], object.sourceInfoJson);
  writer.writeString(offsets[3], object.sourceType);
  writer.writeDateTime(offsets[4], object.updatedAt);
}

SourceMatchEntity _sourceMatchEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SourceMatchEntity();
  object.entityId = reader.readString(offsets[0]);
  object.id = id;
  object.mediaType = reader.readString(offsets[1]);
  object.sourceInfoJson = reader.readString(offsets[2]);
  object.sourceType = reader.readString(offsets[3]);
  object.updatedAt = reader.readDateTime(offsets[4]);
  return object;
}

P _sourceMatchEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _sourceMatchEntityGetId(SourceMatchEntity object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _sourceMatchEntityGetLinks(
    SourceMatchEntity object) {
  return [];
}

void _sourceMatchEntityAttach(
    IsarCollection<dynamic> col, Id id, SourceMatchEntity object) {
  object.id = id;
}

extension SourceMatchEntityByIndex on IsarCollection<SourceMatchEntity> {
  Future<SourceMatchEntity?> getByEntityIdMediaType(
      String entityId, String mediaType) {
    return getByIndex(r'entityId_mediaType', [entityId, mediaType]);
  }

  SourceMatchEntity? getByEntityIdMediaTypeSync(
      String entityId, String mediaType) {
    return getByIndexSync(r'entityId_mediaType', [entityId, mediaType]);
  }

  Future<bool> deleteByEntityIdMediaType(String entityId, String mediaType) {
    return deleteByIndex(r'entityId_mediaType', [entityId, mediaType]);
  }

  bool deleteByEntityIdMediaTypeSync(String entityId, String mediaType) {
    return deleteByIndexSync(r'entityId_mediaType', [entityId, mediaType]);
  }

  Future<List<SourceMatchEntity?>> getAllByEntityIdMediaType(
      List<String> entityIdValues, List<String> mediaTypeValues) {
    final len = entityIdValues.length;
    assert(mediaTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([entityIdValues[i], mediaTypeValues[i]]);
    }

    return getAllByIndex(r'entityId_mediaType', values);
  }

  List<SourceMatchEntity?> getAllByEntityIdMediaTypeSync(
      List<String> entityIdValues, List<String> mediaTypeValues) {
    final len = entityIdValues.length;
    assert(mediaTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([entityIdValues[i], mediaTypeValues[i]]);
    }

    return getAllByIndexSync(r'entityId_mediaType', values);
  }

  Future<int> deleteAllByEntityIdMediaType(
      List<String> entityIdValues, List<String> mediaTypeValues) {
    final len = entityIdValues.length;
    assert(mediaTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([entityIdValues[i], mediaTypeValues[i]]);
    }

    return deleteAllByIndex(r'entityId_mediaType', values);
  }

  int deleteAllByEntityIdMediaTypeSync(
      List<String> entityIdValues, List<String> mediaTypeValues) {
    final len = entityIdValues.length;
    assert(mediaTypeValues.length == len,
        'All index values must have the same length');
    final values = <List<dynamic>>[];
    for (var i = 0; i < len; i++) {
      values.add([entityIdValues[i], mediaTypeValues[i]]);
    }

    return deleteAllByIndexSync(r'entityId_mediaType', values);
  }

  Future<Id> putByEntityIdMediaType(SourceMatchEntity object) {
    return putByIndex(r'entityId_mediaType', object);
  }

  Id putByEntityIdMediaTypeSync(SourceMatchEntity object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'entityId_mediaType', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByEntityIdMediaType(List<SourceMatchEntity> objects) {
    return putAllByIndex(r'entityId_mediaType', objects);
  }

  List<Id> putAllByEntityIdMediaTypeSync(List<SourceMatchEntity> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'entityId_mediaType', objects,
        saveLinks: saveLinks);
  }
}

extension SourceMatchEntityQueryWhereSort
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QWhere> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SourceMatchEntityQueryWhere
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QWhereClause> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      entityIdEqualToAnyMediaType(String entityId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'entityId_mediaType',
        value: [entityId],
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      entityIdNotEqualToAnyMediaType(String entityId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [],
              upper: [entityId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [],
              upper: [entityId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      entityIdMediaTypeEqualTo(String entityId, String mediaType) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'entityId_mediaType',
        value: [entityId, mediaType],
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterWhereClause>
      entityIdEqualToMediaTypeNotEqualTo(String entityId, String mediaType) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId],
              upper: [entityId, mediaType],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId, mediaType],
              includeLower: false,
              upper: [entityId],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId, mediaType],
              includeLower: false,
              upper: [entityId],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'entityId_mediaType',
              lower: [entityId],
              upper: [entityId, mediaType],
              includeUpper: false,
            ));
      }
    });
  }
}

extension SourceMatchEntityQueryFilter
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QFilterCondition> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'entityId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'entityId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'entityId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'entityId',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      entityIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'entityId',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mediaType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mediaType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mediaType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaType',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      mediaTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mediaType',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceInfoJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceInfoJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceInfoJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceInfoJson',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceInfoJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceInfoJson',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceType',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      sourceTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceType',
        value: '',
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SourceMatchEntityQueryObject
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QFilterCondition> {}

extension SourceMatchEntityQueryLinks
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QFilterCondition> {}

extension SourceMatchEntityQuerySortBy
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QSortBy> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByEntityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'entityId', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByEntityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'entityId', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByMediaType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaType', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByMediaTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaType', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortBySourceInfoJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceInfoJson', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortBySourceInfoJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceInfoJson', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortBySourceType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceType', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortBySourceTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceType', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension SourceMatchEntityQuerySortThenBy
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QSortThenBy> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByEntityId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'entityId', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByEntityIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'entityId', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByMediaType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaType', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByMediaTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaType', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenBySourceInfoJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceInfoJson', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenBySourceInfoJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceInfoJson', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenBySourceType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceType', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenBySourceTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceType', Sort.desc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension SourceMatchEntityQueryWhereDistinct
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct> {
  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct>
      distinctByEntityId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'entityId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct>
      distinctByMediaType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mediaType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct>
      distinctBySourceInfoJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceInfoJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct>
      distinctBySourceType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceType', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SourceMatchEntity, SourceMatchEntity, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension SourceMatchEntityQueryProperty
    on QueryBuilder<SourceMatchEntity, SourceMatchEntity, QQueryProperty> {
  QueryBuilder<SourceMatchEntity, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SourceMatchEntity, String, QQueryOperations> entityIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'entityId');
    });
  }

  QueryBuilder<SourceMatchEntity, String, QQueryOperations>
      mediaTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mediaType');
    });
  }

  QueryBuilder<SourceMatchEntity, String, QQueryOperations>
      sourceInfoJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceInfoJson');
    });
  }

  QueryBuilder<SourceMatchEntity, String, QQueryOperations>
      sourceTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceType');
    });
  }

  QueryBuilder<SourceMatchEntity, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
