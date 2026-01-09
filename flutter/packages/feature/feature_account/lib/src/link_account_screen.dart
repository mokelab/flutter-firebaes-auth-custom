import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'link_account_view_model.dart';

class LinkAccountScreen extends ConsumerStatefulWidget {
  const LinkAccountScreen({super.key, required this.onPop});
  final VoidCallback onPop;

  @override
  ConsumerState<LinkAccountScreen> createState() => _LinkAccountScreenState();
}

class _LinkAccountScreenState extends ConsumerState<LinkAccountScreen> {
  @override
  void initState() {
    super.initState();
    // listenはinitStateでセットアップ
    ref.listenManual<UiState>(linkAccountViewModelProvider, (previous, next) {
      if (next is InitialState) {
        debugPrint('State: InitialState');
        ref.read(linkAccountViewModelProvider.notifier).fetchLinkState();
      } else if (next is LoadingState) {
        debugPrint('State: LoadingState');
      } else if (next is SuccessState) {
        debugPrint('State: SuccessState');
      } else if (next is ErrorState) {
        debugPrint('State: ErrorState, message: ${next.message}');
      } else if (next is LogoutState) {
        debugPrint('State: LogoutState');
        widget.onPop();
      } else {
        debugPrint('State: Unknown');
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final uiState = ref.watch(linkAccountViewModelProvider);
    Widget body = switch (uiState) {
      InitialState() => const Center(child: CircularProgressIndicator()),
      LoadingState() => const Center(child: CircularProgressIndicator()),
      SuccessState(:final providerMap) => _LinkAccountScreenBody(
        providerMap: providerMap,
        onLinkWithMyProvider: (email, password) {
          ref
              .read(linkAccountViewModelProvider.notifier)
              .linkWithMyProvider(email: email, password: password);
        },
        onLinkWithGoogle: () {
          ref.read(linkAccountViewModelProvider.notifier).linkWithGoogle();
        },
        onUnlinkMyProvider: () {
          ref.read(linkAccountViewModelProvider.notifier).unlinkMyProvider();
        },
        onUnlinkProvider: (providerId) {
          ref
              .read(linkAccountViewModelProvider.notifier)
              .unlinkProvider(providerId);
        },
        onLogout: () {
          ref.read(linkAccountViewModelProvider.notifier).logout();
        },
      ),
      ErrorState(:final message) => Center(
        child: Text('エラー: $message', style: const TextStyle(color: Colors.red)),
      ),
      LogoutState() => Container(),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Link Account')),
      body: body,
    );
  }
}

class _LinkAccountScreenBody extends StatelessWidget {
  const _LinkAccountScreenBody({
    required this.providerMap,
    required this.onLinkWithMyProvider,
    required this.onLinkWithGoogle,
    required this.onUnlinkMyProvider,
    required this.onUnlinkProvider,
    required this.onLogout,
  });
  final Map<String, bool> providerMap;
  final VoidCallback onUnlinkMyProvider;
  final void Function(String email, String password) onLinkWithMyProvider;
  final VoidCallback onLinkWithGoogle;
  final void Function(String providerId) onUnlinkProvider;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          title: const Text('MyProvider'),
          trailing: Text(providerMap['myprovider'] == true ? '連携済' : '未連携'),
          onTap: () {
            final isLinked = providerMap['myprovider'] == true;
            if (isLinked) {
              onUnlinkMyProvider();
            } else {
              // bottom sheet表示
              _showLinkMyProviderSheet(context, onLinkWithMyProvider);
            }
          },
        ),
        ListTile(
          title: const Text('Google'),
          trailing: Text(providerMap['google.com'] == true ? '連携済' : '未連携'),
          onTap: () {
            final isLinked = providerMap['google.com'] == true;
            if (isLinked) {
              onUnlinkProvider('google.com');
            } else {
              onLinkWithGoogle();
            }
          },
        ),
        ListTile(
          title: const Text('ログアウト'),
          trailing: const Icon(Icons.logout),
          onTap: () {
            onLogout();
          },
        ),
      ],
    );
  }

  void _showLinkMyProviderSheet(
    BuildContext context,
    void Function(String email, String password) onLinkWithMyProvider,
  ) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    showBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('MyProviderと連携するには、メールアドレスとパスワードを入力してください。'),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'メールアドレス',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(
                  labelText: 'パスワード',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final email = emailController.text.trim();
                  final password = passwordController.text;
                  onLinkWithMyProvider(email, password);
                  Navigator.of(context).pop();
                },
                child: const Text('MyProviderと連携'),
              ),
            ],
          ),
        );
      },
    );
  }
}
