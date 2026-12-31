import 'package:drift/drift.dart';

class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) {
    if (fromDb.isEmpty) return <int>[];

    return fromDb.split(',').map((value) {
      return int.parse(value);
    }).toList();
  }

  @override
  String toSql(List<int> value) => value.join(',');
}
