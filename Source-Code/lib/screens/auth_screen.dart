import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_state_scope.dart';
import '../widgets/kadhora_ornament.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _rememberSession = true;
  bool _initializedRemember = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedRemember) {
      _initializedRemember = true;
      _rememberSession = AppStateScope.of(context).rememberSession;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _switchMode(bool signUp) {
    if (_isSignUp == signUp) return;
    AppStateScope.of(context).clearAuthError();
    _formKey.currentState?.reset();
    setState(() {
      _isSignUp = signUp;
      _obscurePassword = true;
      _obscureConfirm = true;
    });
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    FocusScope.of(context).unfocus();
    final state = AppStateScope.of(context);
    if (_isSignUp) {
      await state.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        rememberSession: _rememberSession,
      );
    } else {
      await state.signIn(
        email: _emailController.text,
        password: _passwordController.text,
        rememberSession: _rememberSession,
      );
    }
  }

  Future<void> _showForgotPasswordSheet() async {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final newPassCtrl = TextEditingController();
    final sheetKey = GlobalKey<FormState>();
    String? sheetError;
    bool obscureNew = true;
    bool submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? KadhoraColors.darkCard
          : KadhoraColors.cardWhite,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final state = AppStateScope.of(context);
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
                child: Form(
                  key: sheetKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Reset Password',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enter your registered email and choose a new password.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        enabled: !submitting,
                        validator: (v) => AuthService.validateEmail(v ?? ''),
                        decoration: const InputDecoration(
                          labelText: 'Email address',
                          prefixIcon: Icon(Icons.mail_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: newPassCtrl,
                        obscureText: obscureNew,
                        enabled: !submitting,
                        validator: (v) => AuthService.validatePassword(v ?? ''),
                        decoration: InputDecoration(
                          labelText: 'New password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setModalState(() => obscureNew = !obscureNew),
                            icon: Icon(
                              obscureNew
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (sheetError != null) ...[
                        const SizedBox(height: 12),
                        _ErrorBanner(message: sheetError!),
                      ],
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: submitting
                            ? null
                            : () async {
                                if (!sheetKey.currentState!.validate()) return;
                                setModalState(() {
                                  submitting = true;
                                  sheetError = null;
                                });
                                final err = await state.resetPassword(
                                  email: emailCtrl.text,
                                  newPassword: newPassCtrl.text,
                                );
                                if (!sheetContext.mounted) return;
                                if (err != null) {
                                  setModalState(() {
                                    submitting = false;
                                    sheetError = err;
                                  });
                                } else {
                                  Navigator.of(sheetContext).pop();
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password updated. You can now sign in.',
                                      ),
                                    ),
                                  );
                                }
                              },
                        child: submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Update password'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    emailCtrl.dispose();
    newPassCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final borderColor =
        isDark ? KadhoraColors.darkBorder : KadhoraColors.borderParchment;
    final primaryAccent =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  const KadhoraBrandMark(size: 62),
                  const SizedBox(height: 16),
                  Text(
                    AppConstants.appName,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      letterSpacing: 3.2,
                      color: primaryAccent,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const KadhoraOrnamentDivider(
                    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 18),
                  ),

                  // Framed heritage auth card
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor),
                      boxShadow: isDark ? null : KadhoraColors.cardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Mode switcher (Sign In / Create Account)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? KadhoraColors.darkSurface
                                    : KadhoraColors.parchment,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _ModeTabButton(
                                      label: 'Sign In',
                                      selected: !_isSignUp,
                                      onTap: () => _switchMode(false),
                                    ),
                                  ),
                                  Expanded(
                                    child: _ModeTabButton(
                                      label: 'Create Account',
                                      selected: _isSignUp,
                                      onTap: () => _switchMode(true),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: _isSignUp
                                  ? Column(
                                      key: const ValueKey('signup_name'),
                                      children: [
                                        TextFormField(
                                          controller: _nameController,
                                          enabled: !state.isAuthBusy,
                                          textInputAction: TextInputAction.next,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          validator: (v) =>
                                              AuthService.validateName(v ?? ''),
                                          decoration: const InputDecoration(
                                            labelText: 'Full name',
                                            prefixIcon:
                                                Icon(Icons.person_outline_rounded),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('login_empty'),
                                    ),
                            ),

                            TextFormField(
                              controller: _emailController,
                              enabled: !state.isAuthBusy,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (v) =>
                                  AuthService.validateEmail(v ?? ''),
                              decoration: const InputDecoration(
                                labelText: 'Email address',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 14),

                            TextFormField(
                              controller: _passwordController,
                              enabled: !state.isAuthBusy,
                              obscureText: _obscurePassword,
                              textInputAction: _isSignUp
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onFieldSubmitted: (_) {
                                if (!_isSignUp) _submit();
                              },
                              validator: (v) =>
                                  AuthService.validatePassword(v ?? ''),
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                            ),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: _isSignUp
                                  ? Column(
                                      key: const ValueKey('signup_confirm'),
                                      children: [
                                        const SizedBox(height: 14),
                                        TextFormField(
                                          controller: _confirmController,
                                          enabled: !state.isAuthBusy,
                                          obscureText: _obscureConfirm,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) => _submit(),
                                          validator: (v) {
                                            if ((v ?? '').isEmpty) {
                                              return 'Please confirm your password.';
                                            }
                                            if (v != _passwordController.text) {
                                              return 'Passwords do not match.';
                                            }
                                            return null;
                                          },
                                          decoration: InputDecoration(
                                            labelText: 'Confirm password',
                                            prefixIcon: const Icon(
                                                Icons.verified_user_outlined),
                                            suffixIcon: IconButton(
                                              onPressed: () => setState(() =>
                                                  _obscureConfirm =
                                                      !_obscureConfirm),
                                              icon: Icon(
                                                _obscureConfirm
                                                    ? Icons.visibility_outlined
                                                    : Icons
                                                        .visibility_off_outlined,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('confirm_empty'),
                                    ),
                            ),

                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberSession,
                                  activeColor: primaryAccent,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  onChanged: state.isAuthBusy
                                      ? null
                                      : (val) => setState(
                                            () => _rememberSession = val ?? true,
                                          ),
                                ),
                                Expanded(
                                  child: Text(
                                    'Remember session',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? KadhoraColors.darkText
                                          : KadhoraColors.inkEspresso,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (!_isSignUp)
                                  TextButton(
                                    onPressed: state.isAuthBusy
                                        ? null
                                        : _showForgotPasswordSheet,
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                    ),
                                    child: const Text('Forgot password?'),
                                  ),
                              ],
                            ),

                            if (state.authError != null) ...[
                              const SizedBox(height: 10),
                              _ErrorBanner(message: state.authError!),
                            ],

                            const SizedBox(height: 18),
                            FilledButton(
                              onPressed: state.isAuthBusy ? null : _submit,
                              style: FilledButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 15),
                              ),
                              child: state.isAuthBusy
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      _isSignUp ? 'Create Account' : 'Sign In',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  Text(
                    'Local offline-first reader accounts stored securely on this device.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(color: muted),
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

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBg = isDark ? KadhoraColors.darkCard : KadhoraColors.cardWhite;
    final activeFg =
        isDark ? KadhoraColors.marigoldGold : KadhoraColors.templeCrimson;
    final muted = isDark ? KadhoraColors.darkMuted : KadhoraColors.mutedTaupe;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected && !isDark ? KadhoraColors.softShadow : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? activeFg : muted,
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x148F3026),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: KadhoraColors.templeCrimson.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: KadhoraColors.templeCrimson,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: KadhoraColors.templeCrimson,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
