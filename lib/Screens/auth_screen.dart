import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Controllers/app_controller.dart';
import '../Controllers/auth_controller.dart';
import '../Services/auth_service.dart';
import '../Theme/app_theme.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';

/// Entrada obligatoria: correo y contraseña, o Google.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool creating = false;
  bool adult = false;
  bool showPassword = false;
  String? localError;
  String? info;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  bool get _emailOk => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.text.trim());

  Future<void> _submit() async {
    final l = context.l;
    final auth = context.read<AuthController>();
    setState(() {
      localError = null;
      info = null;
    });
    if (!_emailOk) return setState(() => localError = l.emailInvalid);
    if (password.text.length < 8) return setState(() => localError = l.passwordShort);
    if (creating && !adult) return setState(() => localError = l.ageRequired);
    if (creating) {
      final r = await auth.signUp(email.text, password.text);
      if (r == SignUpResult.confirmEmail && mounted) setState(() => info = l.confirmEmailSent);
    } else {
      await auth.signIn(email.text, password.text);
    }
  }

  Future<void> _reset() async {
    final l = context.l;
    if (!_emailOk) return setState(() => localError = l.emailInvalid);
    final ok = await context.read<AuthController>().sendPasswordReset(email.text);
    if (ok && mounted) toast(context, l.resetSent);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final auth = context.watch<AuthController>();
    final app = context.read<AppController>();
    final error = localError ?? (auth.error == null ? null : authFailureText(l, auth.error!));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(padding: const EdgeInsets.all(24), children: [
              const Center(child: StarBadge(size: 84)),
              const SizedBox(height: 16),
              Text(l.authTitle,
                  textAlign: TextAlign.center, style: context.text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.authSubtitle, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Center(
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: 'es', label: Text(l.langEs)),
                    ButtonSegment(value: 'en', label: Text(l.langEn)),
                  ],
                  selected: {Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'es'},
                  onSelectionChanged: (s) => app.setLocale(s.first),
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text(l.tabSignIn)),
                  ButtonSegment(value: true, label: Text(l.tabSignUp)),
                ],
                selected: {creating},
                onSelectionChanged: (s) => setState(() {
                  creating = s.first;
                  localError = null;
                  info = null;
                  auth.clearError();
                }),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l.emailField),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: password,
                obscureText: !showPassword,
                autofillHints: [creating ? AutofillHints.newPassword : AutofillHints.password],
                decoration: InputDecoration(
                  labelText: l.passwordField,
                  helperText: creating ? l.passwordHint : null,
                  suffixIcon: IconButton(
                    tooltip: showPassword ? l.hidePassword : l.showPassword,
                    icon: Icon(showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => showPassword = !showPassword),
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
              if (creating)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l.ageCheck),
                  value: adult,
                  onChanged: (v) => setState(() => adult = v ?? false),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error, style: TextStyle(color: context.scheme.error)),
                ),
              if (info != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(info!, style: TextStyle(color: context.tones.mint.fg, fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: auth.busy ? null : _submit,
                child: auth.busy
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(creating ? l.signUpButton : l.signInButton),
              ),
              if (!creating) TextButton(onPressed: auth.busy ? null : _reset, child: Text(l.forgotPassword)),
              const SizedBox(height: 8),
              Row(children: [
                const Expanded(child: Divider()),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l.orDivider)),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.g_mobiledata_rounded, size: 32),
                label: Text(l.googleButton),
                onPressed: auth.busy ? null : () => auth.signInWithGoogle(),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
