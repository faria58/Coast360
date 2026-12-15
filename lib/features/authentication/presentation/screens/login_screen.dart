import 'package:flutter/material.dart';

import '../../../../core/widgets/app_logo.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/services/locale_service.dart';
import '../cubit/auth_cubit.dart';

/// The first screen anyone sees, and the only one that genuinely requires a
/// connection — so it does two jobs beyond taking credentials: it sets the
/// language before the officer has to read anything else, and it says up front
/// when the device is offline rather than letting them type a password and fail.
///
/// Layout is a branded header with the form card lifted over its lower edge.
/// That keeps the inputs and the button in the lower half of the screen, within
/// thumb reach on the large, cheap handsets these officers carry.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userId = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _obscure = true;

  @override
  void dispose() {
    _userId.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().signIn(
      userId: _userId.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    // On a short screen, or once the keyboard is up, the header shrinks so the
    // fields never get pushed out of view.
    final keyboardOpen = media.viewInsets.bottom > 0;
    final headerHeight = keyboardOpen
        ? 180.0
        : (media.size.height * 0.36).clamp(240.0, 320.0);

    return Scaffold(
      backgroundColor: context.colors.surfaceContainer,
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (_, state) => state is AuthFailed,
        listener: (context, state) {
          if (state is! AuthFailed) return;
          final failure = state.failure;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    Icon(
                      failure.isOffline
                          ? Icons.cloud_off_outlined
                          : Icons.error_outline,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(failure.message)),
                  ],
                ),
                // Offline is grey, not red: it is a condition, not a mistake
                // the officer made.
                backgroundColor: failure.isOffline
                    ? context.semantics.offline
                    : context.semantics.danger,
              ),
            );
        },
        builder: (context, state) {
          final busy = state is AuthAuthenticating;

          return Stack(
            children: [
              _Header(height: headerHeight, compact: keyboardOpen),
              SafeArea(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    children: [
                      // Card overlaps the header's curve by 32px.
                      SizedBox(height: headerHeight - 32),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _FormCard(
                          formKey: _formKey,
                          userId: _userId,
                          password: _password,
                          passwordFocus: _passwordFocus,
                          obscure: _obscure,
                          busy: busy,
                          onToggleObscure: () =>
                              setState(() => _obscure = !_obscure),
                          onSubmit: _submit,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const _OfflineNotice(),
                      const SizedBox(height: 28),
                      const _Footer(),
                      SizedBox(height: media.viewInsets.bottom > 0 ? 16 : 32),
                    ],
                  ),
                ),
              ),
              const Positioned(top: 0, right: 0, child: _LanguageToggle()),
            ],
          );
        },
      ),
    );
  }
}

/// Branded header. The gradient and mark are placeholders — COAST's logo and
/// brand hex codes have not been supplied, so both live in one place
/// (`AppColors`) and swapping them rebrands the app.
class _Header extends StatelessWidget {
  const _Header({required this.height, required this.compact});

  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 8, 28, 44),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // On a light tile: the logo's waves are the same blue as this
              // gradient and would otherwise vanish into it.
              AppLogo.onBrand(height: compact ? 28 : 40),
              const SizedBox(height: 16),
              Text(
                l10n.appName,
                style: TextStyle(
                  fontSize: compact ? 22 : 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.loginTagline,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.formKey,
    required this.userId,
    required this.password,
    required this.passwordFocus,
    required this.obscure,
    required this.busy,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController userId;
  final TextEditingController password;
  final FocusNode passwordFocus;
  final bool obscure;
  final bool busy;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.loginTitle,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: context.colors.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.loginSubtitle,
              style: TextStyle(
                fontSize: 13,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: userId,
              enabled: !busy,
              // Officer ids are numeric (4899), so the number pad opens by
              // default — one less thing to fight on a small keyboard.
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) => passwordFocus.requestFocus(),
              decoration: InputDecoration(
                labelText: l10n.loginUserId,
                prefixIcon: const Icon(Icons.badge_outlined, size: 20),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.loginErrorUserIdRequired
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: password,
              focusNode: passwordFocus,
              enabled: !busy,
              obscureText: obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                labelText: l10n.loginPassword,
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                suffixIcon: IconButton(
                  onPressed: onToggleObscure,
                  tooltip: obscure ? 'Show password' : 'Hide password',
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                ),
              ),
              validator: (value) => (value ?? '').isEmpty
                  ? l10n.loginErrorPasswordRequired
                  : null,
            ),
            const SizedBox(height: 26),
            FilledButton(
              onPressed: busy ? null : onSubmit,
              child: busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(l10n.loginSubmit),
            ),
          ],
        ),
      ),
    );
  }
}

/// Language switcher.
///
/// Sits on the login screen because it is the one screen an officer reaches
/// before they can navigate anywhere — putting it in settings would mean
/// signing in through a language they may not read in order to change it.
class _LanguageToggle extends StatefulWidget {
  const _LanguageToggle();

  @override
  State<_LanguageToggle> createState() => _LanguageToggleState();
}

class _LanguageToggleState extends State<_LanguageToggle> {
  final _service = getIt<LocaleService>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(right: 12, top: 4),
        child: PopupMenuButton<Locale>(
          onSelected: (locale) async {
            await _service.set(locale);
            if (mounted) setState(() {});
          },
          position: PopupMenuPosition.under,
          itemBuilder: (context) => [
            for (final locale in LocaleService.supported)
              PopupMenuItem(
                value: locale,
                child: Row(
                  children: [
                    if (_service.locale?.languageCode == locale.languageCode)
                      Icon(
                        Icons.check,
                        size: 18,
                        color: context.colors.primary,
                      )
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 10),
                    Text(LocaleService.labelFor(locale)),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  _service.currentLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  size: 18,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown only while the device is offline.
///
/// Sign-in is the single action in this app that cannot work without a
/// connection, so it is worth saying before the officer types a password and
/// waits for a timeout. The wording makes clear the limitation is only here —
/// everything after this works offline.
class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connectivity = getIt<ConnectivityService>();

    return StreamBuilder<bool>(
      initialData: connectivity.isOnline,
      stream: connectivity.onStatusChanged,
      builder: (context, snapshot) {
        if (snapshot.data ?? true) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.semantics.offline.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.semantics.offline.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 18,
                  color: context.semantics.offline,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.loginOfflineNotice,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        'COAST Foundation',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: context.colors.onSurfaceVariant.withValues(alpha: 0.8),
        ),
      ),
      const SizedBox(height: 2),
      Text(
        'Micro Finance Programme',
        style: TextStyle(fontSize: 11, color: context.colors.onSurfaceVariant),
      ),
    ],
  );
}
