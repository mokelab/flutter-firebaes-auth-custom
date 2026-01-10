import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:dio/dio.dart';

Future<void> initGoogleSignIn() async {
  await GoogleSignIn.instance.initialize();
}

class LoginTopScreen extends StatefulWidget {
  final VoidCallback onNavigateToMain;
  const LoginTopScreen({super.key, required this.onNavigateToMain});

  @override
  State<LoginTopScreen> createState() => _LoginTopScreenState();
}

class _LoginTopScreenState extends State<LoginTopScreen> {
  Future<void> _signInAnonymously() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
      widget.onNavigateToMain();
    } catch (e) {
      debugPrint('Anonymous login failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ゲストログインに失敗しました')));
      }
    }
  }

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Future<void> _signInWithGoogle(BuildContext context) async {
    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    await FirebaseAuth.instance.signInWithCredential(credential);
    if (!context.mounted) return;
    widget.onNavigateToMain();
  }

  Future<void> _loginWithEmailPassword() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    try {
      final dio = Dio();
      final response = await dio.post(
        'http://10.0.2.2:3000/login',
        data: {'email': email, 'password': password},
      );
      debugPrint('Login success:');
      debugPrint(response.data.toString());

      // レスポンスからtokenを取得
      final token = response.data['token'];
      if (token == null) {
        throw Exception('tokenがレスポンスに含まれていません');
      }

      // 2つ目のAPIにPOST
      final customResponse = await dio.post(
        'http://10.0.2.2:3001/login-with-custom',
        data: {'token': token},
      );
      debugPrint('Custom login success:');
      debugPrint(customResponse.data.toString());

      // customTokenを取得し、Firebase Authでログイン
      final customToken = customResponse.data['customToken'];
      if (customToken == null) {
        throw Exception('customTokenがレスポンスに含まれていません');
      }
      await FirebaseAuth.instance.signInWithCustomToken(customToken);
      debugPrint('Firebase Auth signInWithCustomToken success');
      widget.onNavigateToMain();
    } catch (e) {
      debugPrint('Login failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('ログインに失敗しました')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ログイン')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'メールアドレス',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'パスワード',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loginWithEmailPassword,
                child: const Text('ログイン'),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Divider()),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text('または'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                // icon: Image.asset('assets/google_logo.png', height: 24),
                label: const Text('Googleでログイン'),
                onPressed: () => _signInWithGoogle(context),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _signInAnonymously,
                child: const Text('ゲストでログイン'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
