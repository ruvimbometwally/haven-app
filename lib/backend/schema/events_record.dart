import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class EventsRecord extends FirestoreRecord {
  EventsRecord._(
    super.reference,
    super.data,
  ) {
    _initializeFields();
  }

  // "title" field.
  String? _title;
  String get title => _title ?? '';
  bool hasTitle() => _title != null;

  // "start_time" field.
  DateTime? _startTime;
  DateTime? get startTime => _startTime;
  bool hasStartTime() => _startTime != null;

  // "end_time" field.
  DateTime? _endTime;
  DateTime? get endTime => _endTime;
  bool hasEndTime() => _endTime != null;

  // "category" field.
  String? _category;
  String get category => _category ?? '';
  bool hasCategory() => _category != null;

  // "description" field.
  String? _description;
  String get description => _description ?? '';
  bool hasDescription() => _description != null;

  // "couple_ref" field.
  DocumentReference? _coupleRef;
  DocumentReference? get coupleRef => _coupleRef;
  bool hasCoupleRef() => _coupleRef != null;

  // "is_all_day" field.
  bool? _isAllDay;
  bool get isAllDay => _isAllDay ?? false;
  bool hasIsAllDay() => _isAllDay != null;

  // "repeat_mode" field.
  String? _repeatMode;
  String get repeatMode => _repeatMode ?? 'None';
  bool hasRepeatMode() => _repeatMode != null;

  // "repeat_until" field.
  DateTime? _repeatUntil;
  DateTime? get repeatUntil => _repeatUntil;
  bool hasRepeatUntil() => _repeatUntil != null;

  // "exceptions" field.
  List<DateTime>? _exceptions;
  List<DateTime> get exceptions => _exceptions ?? const [];
  bool hasExceptions() => _exceptions != null;

  void _initializeFields() {
    _title = snapshotData['title'] as String?;
    _startTime = snapshotData['start_time'] as DateTime?;
    _endTime = snapshotData['end_time'] as DateTime?;
    _category = snapshotData['category'] as String?;
    _description = snapshotData['description'] as String?;
    _coupleRef = snapshotData['couple_ref'] as DocumentReference?;
    _isAllDay = snapshotData['is_all_day'] as bool?;
    _repeatMode = snapshotData['repeat_mode'] as String?;
    _repeatUntil = snapshotData['repeat_until'] as DateTime?;
    _exceptions = getDataList<DateTime>(snapshotData['exceptions']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('events');

  static Stream<EventsRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => EventsRecord.fromSnapshot(s));

  static Future<EventsRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => EventsRecord.fromSnapshot(s));

  static EventsRecord fromSnapshot(DocumentSnapshot snapshot) => EventsRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static EventsRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      EventsRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'EventsRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is EventsRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createEventsRecordData({
  String? title,
  DateTime? startTime,
  DateTime? endTime,
  String? category,
  String? description,
  DocumentReference? coupleRef,
  bool? isAllDay,
  String? repeatMode,
  DateTime? repeatUntil,
  List<DateTime>? exceptions,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'title': title,
      'start_time': startTime,
      'end_time': endTime,
      'category': category,
      'description': description,
      'couple_ref': coupleRef,
      'is_all_day': isAllDay,
      'repeat_mode': repeatMode,
      'repeat_until': repeatUntil,
      'exceptions': exceptions,
    }.withoutNulls,
  );

  return firestoreData;
}

class EventsRecordDocumentEquality implements Equality<EventsRecord> {
  const EventsRecordDocumentEquality();

  @override
  bool equals(EventsRecord? e1, EventsRecord? e2) {
    const listEquality = ListEquality();
    return e1?.title == e2?.title &&
        e1?.startTime == e2?.startTime &&
        e1?.endTime == e2?.endTime &&
        e1?.category == e2?.category &&
        e1?.description == e2?.description &&
        e1?.coupleRef == e2?.coupleRef &&
        e1?.isAllDay == e2?.isAllDay &&
        e1?.repeatMode == e2?.repeatMode &&
        e1?.repeatUntil == e2?.repeatUntil &&
        listEquality.equals(e1?.exceptions, e2?.exceptions);
  }

  @override
  int hash(EventsRecord? e) => const ListEquality().hash([
        e?.title,
        e?.startTime,
        e?.endTime,
        e?.category,
        e?.description,
        e?.coupleRef,
        e?.isAllDay,
        e?.repeatMode,
        e?.repeatUntil,
        e?.exceptions
      ]);

  @override
  bool isValidKey(Object? o) => o is EventsRecord;
}
