import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'widgets.dart';

/// Shared frame for login, register, OTP and password screens:
/// logo, heading, and the form inside one card.
class AuthShell extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final bool showLogo;
  final bool showBack;

  const AuthShell({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.showLogo = true,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: showBack
          ? AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: AppTokens.text,
              elevation: 0,
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (showLogo)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Image.asset('assets/images/logobg.png', width: 170, fit: BoxFit.contain),
                  ),
                Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTokens.text)),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(subtitle!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppTokens.textMuted)),
                ],
                const SizedBox(height: 20),
                AppCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width primary button used on auth screens.
class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const AuthButton(this.label, {super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 50,
        child: ElevatedButton(
          onPressed: onPressed,
          child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
      );
}
