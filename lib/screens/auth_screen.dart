import 'package:flutter/material.dart';

import '../app.dart';
import '../services/auth_service.dart';
import 'common_widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.firebaseReady,
    required this.onDemo,
  });

  final bool firebaseReady;
  final VoidCallback onDemo;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const _demoEmail = 'demo@yanyana.app';
  static const _demoPassword = 'YanYana123!';

  bool _busy = false;
  bool _hidePassword = true;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: _demoEmail);
    _passwordController = TextEditingController(text: _demoPassword);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!widget.firebaseReady) {
      _showMessage(
        'Google girişi için Firebase ayarını ekleyin. Şimdilik demo modunu açabilirsiniz.',
      );
      return;
    }

    setState(() => _busy = true);
    try {
      await AuthService.instance.signInWithGoogle();
    } catch (error) {
      if (!mounted) return;
      _showMessage(
        error
            .toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('Bad state: ', ''),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _enterDemo() {
    final email = _emailController.text.trim().toLowerCase();
    final password = _passwordController.text;
    if (email != _demoEmail || password != _demoPassword) {
      _showMessage('Demo e-posta veya şifresi doğru değil.');
      return;
    }
    widget.onDemo();
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 470),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(),
                  const SizedBox(height: 36),
                  _WelcomeIllustration(compact: width < 390),
                  const SizedBox(height: 30),
                  Text(
                    'Planın varsa,\neşlik edecek biri var.',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: width < 390 ? 34 : 39,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Koşu, paintball, kahve… Bir plan aç, sana katılmak isteyenlerle tanış.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 27),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _signIn,
                      icon: _busy
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const _GoogleLetter(),
                      label: Text(
                        _busy
                            ? 'Google ile bağlanılıyor…'
                            : 'Google ile devam et',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        backgroundColor: AppColors.paper,
                        minimumSize: const Size(0, 54),
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.greenPale,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.lock_open_rounded,
                                color: AppColors.green,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Demo hesabı',
                                style: TextStyle(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const Text(
                              'ÖRNEK',
                              style: TextStyle(
                                color: AppColors.green,
                                fontSize: 10,
                                letterSpacing: .7,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'E-posta',
                            prefixIcon: Icon(Icons.mail_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          decoration: InputDecoration(
                            labelText: 'Şifre',
                            prefixIcon: const Icon(Icons.key_rounded),
                            suffixIcon: IconButton(
                              tooltip: _hidePassword
                                  ? 'Şifreyi göster'
                                  : 'Şifreyi gizle',
                              onPressed: () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                              icon: Icon(
                                _hidePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'demo@yanyana.app  ·  YanYana123!',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                            letterSpacing: .1,
                          ),
                        ),
                        const SizedBox(height: 13),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _enterDemo,
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: const Text('Demo hesabıyla giriş yap'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.greenPale,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.greenDark,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.firebaseReady
                                ? 'Yeni Google hesabı ile giriş yaptığında uygulama profilin otomatik oluşturulur.'
                                : 'Google girişi Firebase ayarı ister. Demo hesabı hemen açılır ve örnek akışları denemeni sağlar.',
                            style: const TextStyle(
                              color: AppColors.greenDark,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      'Birlikte planlamak daha güzel.',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleLetter extends StatelessWidget {
  const _GoogleLetter();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 20,
    child: Text(
      'G',
      style: TextStyle(
        color: Color(0xFF4285F4),
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
    height: compact ? 178 : 205,
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.greenPale,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          right: -18,
          top: -40,
          child: _Circle(size: 160, color: const Color(0xFFCCE4D2)),
        ),
        Positioned(
          left: 48,
          bottom: -55,
          child: _Circle(size: 150, color: const Color(0xFFDDEACC)),
        ),
        Positioned(
          left: 26,
          top: 27,
          child: _ActivitySticker(
            icon: Icons.directions_run_rounded,
            label: 'koşu',
            angle: -.07,
          ),
        ),
        Positioned(
          right: 31,
          top: 34,
          child: _ActivitySticker(
            icon: Icons.sports_martial_arts_rounded,
            label: 'paintball',
            angle: .05,
          ),
        ),
        Positioned(
          left: 104,
          bottom: 20,
          child: _ActivitySticker(
            icon: Icons.local_cafe_rounded,
            label: 'kahve',
            angle: .03,
          ),
        ),
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: 0,
          child: Center(
            child: CircleAvatar(
              radius: 43,
              backgroundColor: AppColors.green,
              child: Icon(Icons.group_rounded, color: Colors.white, size: 42),
            ),
          ),
        ),
        Positioned(
          right: 78,
          bottom: 23,
          child: Container(
            width: 13,
            height: 13,
            decoration: const BoxDecoration(
              color: AppColors.orange,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          left: 65,
          bottom: 18,
          child: Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Circle extends StatelessWidget {
  const _Circle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _ActivitySticker extends StatelessWidget {
  const _ActivitySticker({
    required this.icon,
    required this.label,
    required this.angle,
  });

  final IconData icon;
  final String label;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.green),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );
}
