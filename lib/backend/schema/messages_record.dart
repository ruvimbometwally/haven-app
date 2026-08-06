import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class MessagesRecord extends FirestoreRecord {
  MessagesRecord._(
    super.reference,
    super.data,
  ) {
    _initializeFields();
  }

  // "content" field.
  String? _content;
  String get content => _content ?? '';
  bool hasContent() => _content != null;

  // "sender_ref" field.
  DocumentReference? _senderRef;
  DocumentReference? get senderRef => _senderRef;
  bool hasSenderRef() => _senderRef != null;

  // "couple_ref" field.
  DocumentReference? _coupleRef;
  DocumentReference? get coupleRef => _coupleRef;
  bool hasCoupleRef() => _coupleRef != null;

  // "timestamp" field.
  DateTime? _timestamp;
  DateTime? get timestamp => _timestamp;
  bool hasTimestamp() => _timestamp != null;

  // "media_url" field.
  String? _mediaUrl;
  String get mediaUrl => _mediaUrl ?? '';
  bool hasMediaUrl() => _mediaUrl != null;

  // "is_voice_note" field.
  bool? _isVoiceNote;
  bool get isVoiceNote => _isVoiceNote ?? false;
  bool hasIsVoiceNote() => _isVoiceNote != null;

  // "is_pinned" field.
  bool? _isPinned;
  bool get isPinned => _isPinned ?? false;
  bool hasIsPinned() => _isPinned != null;

  void _initializeFields() {
    _content = snapshotData['content'] as String?;
    _senderRef = snapshotData['sender_ref'] as DocumentReference?;
    _coupleRef = snapshotData['couple_ref'] as DocumentReference?;
    _timestamp = snapshotData['timestamp'] as DateTime?;
    _mediaUrl = snapshotData['media_url'] as String?;
    _isVoiceNote = snapshotData['is_voice_note'] as bool?;
    _isPinned = snapshotData['is_pinned'] as bool?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('messages');

  static Stream<MessagesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => MessagesRecord.fromSnapshot(s));

  static Future<MessagesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => MessagesRecord.fromSnapshot(s));

  static MessagesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      MessagesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static MessagesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      MessagesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'MessagesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is MessagesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createMessagesRecordData({
  String? content,
  DocumentReference? senderRef,
  DocumentReference? coupleRef,
  DateTime? timestamp,
  String? mediaUrl,
  bool? isVoiceNote,
  bool? isPinned,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'content': content,
      'sender_ref': senderRef,
      'couple_ref': coupleRef,
      'timestamp': timestamp,
      'media_url': mediaUrl,
      'is_voice_note': isVoiceNote,
      'is_pinned': isPinned,
    }.withoutNulls,
  );

  return firestoreData;
}

class MessagesRecordDocumentEquality implements Equality<MessagesRecord> {
  const MessagesRecordDocumentEquality();

  @override
  bool equals(MessagesRecord? e1, MessagesRecord? e2) {
    return e1?.content == e2?.content &&
        e1?.senderRef == e2?.senderRef &&
        e1?.coupleRef == e2?.coupleRef &&
        e1?.timestamp == e2?.timestamp &&
        e1?.mediaUrl == e2?.mediaUrl &&
        e1?.isVoiceNote == e2?.isVoiceNote &&
        e1?.isPinned == e2?.isPinned;
  }

  @override
  int hash(MessagesRecord? e) => const ListEquality().hash([
        e?.content,
        e?.senderRef,
        e?.coupleRef,
        e?.timestamp,
        e?.mediaUrl,
        e?.isVoiceNote,
        e?.isPinned
      ]);

  @override
  bool isValidKey(Object? o) => o is MessagesRecord;
}
