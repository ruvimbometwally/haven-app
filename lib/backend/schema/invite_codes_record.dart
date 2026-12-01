import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

/// Minimal lookup table for partner pairing.
///
/// The document id IS the invite code (e.g. `OL-A1B2C3`) and the
/// document holds only the owner's Auth uid — no email, name, photo
/// or FCM token. The join flow resolves a code with a direct document
/// get (`InviteCodesRecord.collection.doc(code).get()`), never a
/// collection query, which is what lets the Firestore rules deny
/// `list` on `users` entirely.
///
/// Created alongside the user doc at sign-up (see `maybeCreateUser`
/// and `CreateAccountWidget`), and backfilled for pre-existing users
/// by `ensureInviteCodeDocument` on their next sign-in.
class InviteCodesRecord extends FirestoreRecord {
  InviteCodesRecord._(
    super.reference,
    super.data,
  ) {
    _initializeFields();
  }

  // "uid" field — the Auth uid of the user this code belongs to.
  String? _uid;
  String get uid => _uid ?? '';
  bool hasUid() => _uid != null;

  void _initializeFields() {
    _uid = snapshotData['uid'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('invite_codes');

  static Stream<InviteCodesRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => InviteCodesRecord.fromSnapshot(s));

  static Future<InviteCodesRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => InviteCodesRecord.fromSnapshot(s));

  static InviteCodesRecord fromSnapshot(DocumentSnapshot snapshot) =>
      InviteCodesRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static InviteCodesRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      InviteCodesRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'InviteCodesRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is InviteCodesRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createInviteCodesRecordData({
  String? uid,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'uid': uid,
    }.withoutNulls,
  );

  return firestoreData;
}

class InviteCodesRecordDocumentEquality
    implements Equality<InviteCodesRecord> {
  const InviteCodesRecordDocumentEquality();

  @override
  bool equals(InviteCodesRecord? e1, InviteCodesRecord? e2) {
    return e1?.uid == e2?.uid;
  }

  @override
  int hash(InviteCodesRecord? e) => const ListEquality().hash([e?.uid]);

  @override
  bool isValidKey(Object? o) => o is InviteCodesRecord;
}
