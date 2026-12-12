import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  bool get isSignedIn => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// تسجيل الدخول عبر Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // ألغى المستخدم العملية
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      rethrow;
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint('Sign-Out Error: $e');
    }
  }

  /// حفظ المستويات ونقاط XP والمحطات وعدد الجولات لكل مستخدم في السحابة
  Future<void> saveUserData({
    Map<String, String>? languageLevels,
    int? xp,
    Map<String, List<String>>? completedStations,
    Map<String, Map<String, int>>? stationCounts,
  }) async {
    final user = currentUser;
    if (user == null) return;

    try {
      final Map<String, dynamic> updateData = {
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoURL,
        'lastUpdated': FieldValue.serverTimestamp(),
      };
      if (languageLevels != null) {
        updateData['levels'] = languageLevels;
      }
      if (xp != null) {
        updateData['xp'] = xp;
      }
      if (completedStations != null) {
        updateData['completedStations'] = completedStations;
      }
      if (stationCounts != null) {
        updateData['stationCounts'] = stationCounts;
      }

      await _firestore.collection('users').doc(user.uid).set(
        updateData,
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('Error saving user data to Firestore: $e');
    }
  }

  /// حفظ المستويات فقط لكل لغة في السحابة (للتوافق)
  Future<void> saveUserLevels(Map<String, String> languageLevels) async {
    await saveUserData(languageLevels: languageLevels);
  }

  /// حفظ نقاط XP فقط في السحابة
  Future<void> saveUserXp(int xp) async {
    await saveUserData(xp: xp);
  }

  /// قراءة بيانات المستخدم (المستويات و XP) من السحابة
  Future<Map<String, dynamic>?> fetchUserData() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data();
      }
    } catch (e) {
      debugPrint('Error fetching user data from Firestore: $e');
    }
    return null;
  }

  /// قراءة المستويات المحفوظة للمستخدم من السحابة
  Future<Map<String, String>?> fetchUserLevels() async {
    final data = await fetchUserData();
    if (data != null && data.containsKey('levels') && data['levels'] is Map) {
      final rawMap = data['levels'] as Map;
      return rawMap.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    return null;
  }
}
