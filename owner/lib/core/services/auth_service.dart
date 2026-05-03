import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  final Rxn<User> _firebaseUser = Rxn<User>();
  final RxBool isLoading = false.obs;

  static AuthService get to => Get.find<AuthService>();

  User? get user => _firebaseUser.value;
  String? get uid => _firebaseUser.value?.uid;

  @override
  void onInit() {
    super.onInit();
    _firebaseUser.bindStream(_auth.authStateChanges());
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      
      // 1. Sign in
      final credential = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );

      // 2. Check if user is Admin
      final userDoc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      String role = userDoc.data()?['role'] ?? 'user';
      
      // Special: Auto-promote owner email
      if (email == 'a4avishkar@gmail.com' && role != 'admin') {
        role = 'admin';
        await _firestore.collection('users').doc(credential.user!.uid).set(
          {'role': 'admin'}, 
          SetOptions(merge: true)
        );
      }
      
      if (role != 'admin') {
        await _auth.signOut();
        Get.snackbar(
          'Access Denied', 
          'You do not have owner permissions.',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }
      
    } catch (e) {
      Get.snackbar(
        'Login Error', 
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final String email = userCredential.user?.email ?? '';

      // Check for Admin (Reuse the same checks as email login)
      final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
      String role = userDoc.data()?['role'] ?? 'user';

      if (email == 'a4avishkar@gmail.com' && role != 'admin') {
        role = 'admin';
        await _firestore.collection('users').doc(userCredential.user!.uid).set(
          {'role': 'admin'}, 
          SetOptions(merge: true)
        );
      }

      if (role != 'admin') {
        await logout();
        Get.snackbar('Access Denied', 'You do not have owner permissions.',
          backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Login Error', e.toString(),
        backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
