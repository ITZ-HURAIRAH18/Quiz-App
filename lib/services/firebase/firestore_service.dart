import 'package:cloud_firestore/cloud_firestore.dart';

class QueryFilter {
  final String field;
  final dynamic value;
  const QueryFilter({required this.field, required this.value});
}

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
    String collection,
    String docId,
  ) async {
    return _firestore.collection(collection).doc(docId).get();
  }

  Future<void> setDocument(
    String collection,
    String docId,
    Map<String, dynamic> data,
  ) async {
    await _firestore.collection(collection).doc(docId).set(data);
  }

  Future<void> createDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(collection).doc(docId).set(data);
  }

  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection(collection).doc(docId).update(data);
  }

  Future<void> deleteDocument(String collection, String docId) async {
    await _firestore.collection(collection).doc(docId).delete();
  }

  Future<List<Map<String, dynamic>>> queryCollection({
    required String collection,
    List<QueryFilter>? where,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    var query = _firestore.collection(collection) as Query<Map<String, dynamic>>;
    if (where != null) {
      for (final w in where) {
        query = query.where(w.field, isEqualTo: w.value);
      }
    }
    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((d) => d.data()).toList();
  }

  Future<List<Map<String, dynamic>>> getCollection(
    String collection, {
    List<QueryFilter>? queries,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    return queryCollection(
      collection: collection,
      where: queries,
      orderBy: orderBy,
      descending: descending,
      limit: limit,
    );
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamDocument(
    String collection,
    String docId,
  ) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  Stream<List<Map<String, dynamic>>> streamCollection({
    required String collection,
    List<QueryFilter>? where,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    var query = _firestore.collection(collection) as Query<Map<String, dynamic>>;
    if (where != null) {
      for (final w in where) {
        query = query.where(w.field, isEqualTo: w.value);
      }
    }
    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }
    if (limit != null) {
      query = query.limit(limit);
    }
    return query.snapshots().map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  Future<void> incrementField(
    String collection,
    String docId,
    String field,
    num value,
  ) async {
    await _firestore.collection(collection).doc(docId).update({
      field: FieldValue.increment(value),
    });
  }

  WriteBatch batch() {
    return _firestore.batch();
  }

  DocumentReference docRef(String collection, String docId) {
    return _firestore.collection(collection).doc(docId);
  }

  Future<void> deleteUserRelatedData(String userId) async {
    final batch = _firestore.batch();
    final collections = ['quizzes', 'results', 'notifications', 'leaderboards'];
    for (final col in collections) {
      final docs = await _firestore
          .collection(col)
          .where('userId', isEqualTo: userId)
          .get();
      for (final doc in docs.docs) {
        batch.delete(doc.reference);
      }
    }
    await batch.commit();
  }
}
