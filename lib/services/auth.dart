import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Firebase Authentication (free Spark plan). If the build has no Firebase config,
/// accounts are unavailable and the app works in guest mode.
class AuthService {
  static const _key = String.fromEnvironment('FB_API_KEY');
  static const _appId = String.fromEnvironment('FB_APP_ID');
  static const _project = String.fromEnvironment('FB_PROJECT_ID');
  static const _sender = String.fromEnvironment('FB_SENDER_ID');
  static bool available = false;

  static Future<void> init() async {
    if (_key.isEmpty || _appId.isEmpty || _project.isEmpty) return;
    try {
      await Firebase.initializeApp(
          options: FirebaseOptions(apiKey: _key, appId: _appId, messagingSenderId: _sender, projectId: _project));
      available = true;
    } catch (_) {
      available = false;
    }
  }

  static User? get user => available ? FirebaseAuth.instance.currentUser : null;
  static Stream<User?> get changes => available ? FirebaseAuth.instance.authStateChanges() : const Stream.empty();

  static String message(Object e, bool ar) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email': return ar ? 'البريد الإلكتروني غير صحيح' : 'Invalid email address';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential': return ar ? 'البريد أو كلمة المرور غير صحيحة' : 'Wrong email or password';
        case 'email-already-in-use': return ar ? 'هذا البريد مسجل بالفعل' : 'This email is already registered';
        case 'weak-password': return ar ? 'كلمة المرور ضعيفة (6 أحرف على الأقل)' : 'Password too weak (min 6 characters)';
        case 'network-request-failed': return ar ? 'لا يوجد اتصال بالإنترنت' : 'No internet connection';
        case 'too-many-requests': return ar ? 'محاولات كثيرة، حاول لاحقا' : 'Too many attempts, try later';
        case 'requires-recent-login': return ar ? 'سجل الدخول من جديد ثم أعد المحاولة' : 'Sign in again and retry';
        case 'operation-not-allowed': return ar ? 'تسجيل الدخول بالبريد غير مفعل في إعدادات Firebase' : 'Email sign-in is not enabled in Firebase';
      }
      return e.message ?? e.code;
    }
    return ar ? 'حدث خطأ' : 'Something went wrong';
  }

  static Future<void> register(String email, String pass, String name, bool ar) async {
    final a = FirebaseAuth.instance;
    await a.setLanguageCode(ar ? 'ar' : 'en');
    final c = await a.createUserWithEmailAndPassword(email: email, password: pass);
    await c.user?.updateDisplayName(name);
    await c.user?.sendEmailVerification();
  }

  static Future<void> login(String email, String pass) =>
      FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: pass);

  static Future<void> reset(String email, bool ar) async {
    await FirebaseAuth.instance.setLanguageCode(ar ? 'ar' : 'en');
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  static Future<void> resendVerification() async => user?.sendEmailVerification();
  static Future<void> reload() async => user?.reload();
  static Future<void> logout() => FirebaseAuth.instance.signOut();
  static Future<void> deleteAccount() async => user?.delete();
}
