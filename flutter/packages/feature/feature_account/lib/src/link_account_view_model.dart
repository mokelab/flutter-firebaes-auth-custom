import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';

part 'link_account_view_model.g.dart';

@riverpod
class LinkAccountViewModel extends _$LinkAccountViewModel {
  @override
  UiState build() {
    return InitialState();
  }

  Future<void> fetchLinkState() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // 未ログイン
        state = ErrorState('ユーザーがログインしていません');
        return;
      }
      final idToken = await user.getIdToken();
      debugPrint('idToken: $idToken');

      // DioでGETリクエスト
      final dio = Dio();
      final response = await dio.get(
        'http://10.0.2.2:3001/get-linked-account',
        options: Options(headers: {'Authorization': 'Bearer $idToken'}),
      );
      debugPrint('get-linked-account response: \\${response.data}');
      // provider_idsをMapに変換
      final List<String> allProviders = ['myprovider', 'google.com'];
      final providerIds =
          (response.data['provider_ids'] as List<dynamic>?)?.cast<String>() ??
          [];
      final Map<String, bool> providerMap = {
        for (final provider in allProviders)
          provider: providerIds.contains(provider),
      };
      debugPrint('providerMap: $providerMap');
      // 必要に応じてstateを更新
      state = SuccessState(providerMap);
    } catch (e) {
      state = ErrorState('idToken取得またはリクエストに失敗しました: $e');
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    state = LogoutState();
  }

  Future<void> unlinkProvider(String providerId) async {
    try {
      await FirebaseAuth.instance.currentUser?.unlink(providerId);
      // 再度連携状態を取得
      await fetchLinkState();
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case "no-such-provider":
          debugPrint(
            "The user isn't linked to the provider or the provider "
            "doesn't exist.",
          );
          break;
        default:
          debugPrint("Unknown error.");
      }
    }
    return;
  }

  Future<void> linkWithGoogle() async {
    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    await FirebaseAuth.instance.currentUser?.linkWithCredential(credential);
    // 再度連携状態を取得
    await fetchLinkState();
    return;
  }

  Future<void> unlinkMyProvider() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // 未ログイン
        state = ErrorState('ユーザーがログインしていません');
        return;
      }
      final idToken = await user.getIdToken();
      debugPrint('idToken: $idToken');

      // DioでPOSTリクエスト
      final dio = Dio();
      final response = await dio.post(
        'http://10.0.2.2:3001/unlink-from-custom',
        options: Options(headers: {'Authorization': 'Bearer $idToken'}),
      );
      debugPrint('unlink-from-custom response: \\${response.data}');
      // 再度連携状態を取得
      await fetchLinkState();
    } catch (e) {
      state = ErrorState('idToken取得またはリクエストに失敗しました: $e');
    }
  }

  Future<void> linkWithMyProvider({
    required String email,
    required String password,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        // 未ログイン
        state = ErrorState('ユーザーがログインしていません');
        return;
      }
      final idToken = await user.getIdToken();
      debugPrint('idToken: $idToken');

      // DioでPOSTリクエスト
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

      final linkResponse = await dio.post(
        'http://10.0.2.2:3001/link-with-custom',
        data: {'token': token},
        options: Options(headers: {'Authorization': 'Bearer $idToken'}),
      );
      debugPrint('link-with-custom response: \\${linkResponse.data}');
      // 匿名→通常アカウント連携時のカスタムトークンでサインインし直し
      if (linkResponse.data['customToken'] != null) {
        final customToken = linkResponse.data['customToken'];
        // カスタムトークンでサインインし直す
        await FirebaseAuth.instance.signInWithCustomToken(customToken);
        debugPrint('Signed in with custom token after linking.');
      } else {
        debugPrint('No customToken in link response.');
      }
      // 再度連携状態を取得
      await fetchLinkState();
    } catch (e) {
      if (e is DioException && e.response != null) {
        debugPrint('DioError response data: \\${e.response?.data}');
        state = ErrorState('リンクに失敗しました: \\${e.response?.data}');
      } else {
        state = ErrorState('idToken取得またはリクエストに失敗しました: $e');
      }
    }
  }
}

sealed class UiState {
  const UiState();
}

class InitialState extends UiState {
  const InitialState() : super();
}

class LoadingState extends UiState {
  const LoadingState() : super();
}

class SuccessState extends UiState {
  const SuccessState(this.providerMap) : super();
  final Map<String, bool> providerMap;
}

class ErrorState extends UiState {
  final String message;
  const ErrorState(this.message) : super();
}

class LogoutState extends UiState {
  const LogoutState() : super();
}
