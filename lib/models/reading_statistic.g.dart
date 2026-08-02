// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reading_statistic.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetReadingStatisticCollection on Isar {
  IsarCollection<ReadingStatistic> get readingStatistics => this.collection();
}

const ReadingStatisticSchema = CollectionSchema(
  name: r'ReadingStatistic',
  id: -85499983958001763,
  properties: {
    r'date': PropertySchema(id: 0, name: r'date', type: IsarType.dateTime),
    r'pagesRead': PropertySchema(
      id: 1,
      name: r'pagesRead',
      type: IsarType.long,
    ),
    r'readingTimeSeconds': PropertySchema(
      id: 2,
      name: r'readingTimeSeconds',
      type: IsarType.long,
    ),
  },

  estimateSize: _readingStatisticEstimateSize,
  serialize: _readingStatisticSerialize,
  deserialize: _readingStatisticDeserialize,
  deserializeProp: _readingStatisticDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _readingStatisticGetId,
  getLinks: _readingStatisticGetLinks,
  attach: _readingStatisticAttach,
  version: '3.3.2',
);

int _readingStatisticEstimateSize(
  ReadingStatistic object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _readingStatisticSerialize(
  ReadingStatistic object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.date);
  writer.writeLong(offsets[1], object.pagesRead);
  writer.writeLong(offsets[2], object.readingTimeSeconds);
}

ReadingStatistic _readingStatisticDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ReadingStatistic();
  object.date = reader.readDateTime(offsets[0]);
  object.id = id;
  object.pagesRead = reader.readLong(offsets[1]);
  object.readingTimeSeconds = reader.readLong(offsets[2]);
  return object;
}

P _readingStatisticDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readLong(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _readingStatisticGetId(ReadingStatistic object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _readingStatisticGetLinks(ReadingStatistic object) {
  return [];
}

void _readingStatisticAttach(
  IsarCollection<dynamic> col,
  Id id,
  ReadingStatistic object,
) {
  object.id = id;
}

extension ReadingStatisticQueryWhereSort
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QWhere> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension ReadingStatisticQueryWhere
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QWhereClause> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhereClause>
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

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhereClause>
  idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhereClause>
  idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ReadingStatisticQueryFilter
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QFilterCondition> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  dateEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'date', value: value),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  dateGreaterThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  dateLessThan(DateTime value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'date',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  dateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'date',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  idGreaterThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  pagesReadEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'pagesRead', value: value),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  pagesReadGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'pagesRead',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  pagesReadLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'pagesRead',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  pagesReadBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'pagesRead',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  readingTimeSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'readingTimeSeconds', value: value),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  readingTimeSecondsGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'readingTimeSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  readingTimeSecondsLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'readingTimeSeconds',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterFilterCondition>
  readingTimeSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'readingTimeSeconds',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ReadingStatisticQueryObject
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QFilterCondition> {}

extension ReadingStatisticQueryLinks
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QFilterCondition> {}

extension ReadingStatisticQuerySortBy
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QSortBy> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  sortByPagesRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pagesRead', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  sortByPagesReadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pagesRead', Sort.desc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  sortByReadingTimeSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readingTimeSeconds', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  sortByReadingTimeSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readingTimeSeconds', Sort.desc);
    });
  }
}

extension ReadingStatisticQuerySortThenBy
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QSortThenBy> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByPagesRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pagesRead', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByPagesReadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'pagesRead', Sort.desc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByReadingTimeSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readingTimeSeconds', Sort.asc);
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QAfterSortBy>
  thenByReadingTimeSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'readingTimeSeconds', Sort.desc);
    });
  }
}

extension ReadingStatisticQueryWhereDistinct
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QDistinct> {
  QueryBuilder<ReadingStatistic, ReadingStatistic, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QDistinct>
  distinctByPagesRead() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'pagesRead');
    });
  }

  QueryBuilder<ReadingStatistic, ReadingStatistic, QDistinct>
  distinctByReadingTimeSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'readingTimeSeconds');
    });
  }
}

extension ReadingStatisticQueryProperty
    on QueryBuilder<ReadingStatistic, ReadingStatistic, QQueryProperty> {
  QueryBuilder<ReadingStatistic, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ReadingStatistic, DateTime, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<ReadingStatistic, int, QQueryOperations> pagesReadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'pagesRead');
    });
  }

  QueryBuilder<ReadingStatistic, int, QQueryOperations>
  readingTimeSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'readingTimeSeconds');
    });
  }
}
