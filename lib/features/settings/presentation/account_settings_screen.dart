import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/theme_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import 'delete_account_screen.dart';
import 'privacy_notice_screen.dart';
import '../data/account_security_repository.dart';

part 'account_settings_screen_parts.dart';

const Color _settingsGreen = Color(0xFF0E9F57);
const double _settingsMaxWidth = 720;

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({
    super.key,
    required this.themeController,
  });

  final ThemeController themeController;

  @override
  State<AccountSettingsScreen> createState() =>
      _AccountSettingsScreenState();
}

class _AccountSettingsScreenState
    extends State<AccountSettingsScreen> {
  final AccountSecurityRepository _securityRepository =
      AccountSecurityRepository();

  final ProfileRepository _profileRepository =
      ProfileRepository();

  late final Future<void> _ensureProfileFuture;

  bool _processingSensitiveAction = false;
  bool _refreshingAccount = false;

  @override
  void initState() {
    super.initState();

    _ensureProfileFuture =
        _profileRepository.ensureCurrentProfile();
  }

  Future<void> _changeEmail() async {
    if (_processingSensitiveAction) {
      return;
    }

    final result = await showDialog<_EmailChangeInput>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const _ChangeEmailDialog();
      },
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _processingSensitiveAction = true;
    });

    try {
      await _securityRepository.requestEmailChange(
        currentPassword: result.currentPassword,
        newEmail: result.newEmail,
      );

      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            icon: const Icon(
              CupertinoIcons.envelope_badge,
              color: _settingsGreen,
              size: 34,
            ),
            title: const Text(
              'Revisa tu nuevo correo',
              textAlign: TextAlign.center,
            ),
            content: Text(
              'Enviamos una verificación a:\n\n'
              '${result.newEmail}\n\n'
              'Tu correo no cambiará hasta que abras el enlace de verificación.',
              textAlign: TextAlign.center,
            ),
            actions: [
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
                child: const Text(
                  'Entendido',
                ),
              ),
            ],
          );
        },
      );
    } on AccountSecurityException catch (error) {
      if (!mounted) {
        return;
      }

      _showError(
        error.message,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showError(
        'No se pudo solicitar el cambio de correo.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingSensitiveAction = false;
        });
      }
    }
  }

  Future<void> _changePassword() async {
    if (_processingSensitiveAction) {
      return;
    }

    final result =
        await showDialog<_PasswordChangeInput>(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const _ChangePasswordDialog();
      },
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _processingSensitiveAction = true;
    });

    try {
      await _securityRepository.changePassword(
        currentPassword: result.currentPassword,
        newPassword: result.newPassword,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Contraseña actualizada correctamente.',
          ),
        ),
      );
    } on AccountSecurityException catch (error) {
      if (!mounted) {
        return;
      }

      _showError(
        error.message,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showError(
        'No se pudo cambiar la contraseña.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingSensitiveAction = false;
        });
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    if (_processingSensitiveAction) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            CupertinoIcons.lock_rotation,
            color: _settingsGreen,
            size: 34,
          ),
          title: const Text(
            'Recuperar contraseña',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Firebase enviará un enlace de recuperación al correo asociado actualmente a tu cuenta.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Enviar enlace',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _processingSensitiveAction = true;
    });

    try {
      await _securityRepository
          .sendPasswordResetToCurrentEmail();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enlace de recuperación enviado.',
          ),
        ),
      );
    } on AccountSecurityException catch (error) {
      if (!mounted) {
        return;
      }

      _showError(
        error.message,
      );
    } finally {
      if (mounted) {
        setState(() {
          _processingSensitiveAction = false;
        });
      }
    }
  }

  Future<void> _changePhone(
    UserProfile profile,
  ) async {
    final newPhone = await showDialog<String>(
      context: context,
      builder: (_) {
        return _ChangePhoneDialog(
          currentPhone: profile.phone,
        );
      },
    );

    if (newPhone == null || !mounted) {
      return;
    }

    try {
      await _profileRepository.updateCurrentProfile(
        displayName: profile.displayName,
        phone: newPhone,
        position: profile.position,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newPhone.trim().isEmpty
                ? 'Número de teléfono eliminado.'
                : 'Número de teléfono actualizado.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showError(
        'No se pudo actualizar el número de teléfono.',
      );
    }
  }

  Future<void> _refreshAccount() async {
    if (_refreshingAccount) {
      return;
    }

    setState(() {
      _refreshingAccount = true;
    });

    try {
      await _securityRepository.reloadCurrentUser();

      if (!mounted) {
        return;
      }

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Información de cuenta actualizada.',
          ),
        ),
      );
    } on AccountSecurityException catch (error) {
      if (!mounted) {
        return;
      }

      _showError(
        error.message,
      );
    } finally {
      if (mounted) {
        setState(() {
          _refreshingAccount = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            CupertinoIcons.square_arrow_right,
            color:
                Theme.of(dialogContext).colorScheme.error,
            size: 32,
          ),
          title: const Text(
            'Cerrar sesión',
            textAlign: TextAlign.center,
          ),
          content: const Text(
            '¿Quieres cerrar tu sesión de CanchaYA en este dispositivo?',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancelar',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text(
                'Cerrar sesión',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) {
        return;
      }

      Navigator.of(context).popUntil(
        (route) => route.isFirst,
      );
    } on FirebaseAuthException {
      if (!mounted) {
        return;
      }

      _showError(
        'No se pudo cerrar la sesión.',
      );
    }
  }

  void _showError(
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
      ),
    );
  }

  String _maskEmail(
    String email,
  ) {
    final clean =
        email.trim().toLowerCase();

    if (clean.isEmpty ||
        !clean.contains('@')) {
      return 'No disponible';
    }

    final atIndex =
        clean.lastIndexOf('@');

    if (atIndex <= 0) {
      return 'Correo protegido';
    }

    final local =
        clean.substring(0, atIndex);

    final domain =
        clean.substring(atIndex);

    final visibleCount =
        local.length >= 2 ? 2 : 1;

    final visible =
        local.substring(
      local.length - visibleCount,
    );

    final hiddenCount =
        local.length - visibleCount;

    final hidden =
        List<String>.filled(
      hiddenCount > 0 ? hiddenCount : 2,
      '•',
    ).join();

    return '$hidden$visible$domain';
  }

  String _maskPhone(
    String phone,
  ) {
    final clean =
        phone.trim();

    if (clean.isEmpty) {
      return 'No registrado';
    }

    final digits = clean.replaceAll(
      RegExp(r'\D'),
      '',
    );

    if (digits.isEmpty) {
      return 'Número protegido';
    }

    if (digits.length <= 4) {
      return '••••$digits';
    }

    final lastFour =
        digits.substring(
      digits.length - 4,
    );

    final hidden =
        List<String>.filled(
      digits.length - 4,
      '•',
    ).join();

    return '$hidden$lastFour';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Configuración',
        ),
        actions: [
          IconButton(
            tooltip:
                'Actualizar información',
            onPressed: _refreshingAccount
                ? null
                : _refreshAccount,
            icon: _refreshingAccount
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    CupertinoIcons.refresh,
                  ),
          ),
          const SizedBox(
            width: 6,
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _ensureProfileFuture,
        builder: (
          context,
          ensureSnapshot,
        ) {
          if (ensureSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (ensureSnapshot.hasError) {
            return const _SettingsError(
              message:
                  'No se pudo cargar la configuración de la cuenta.',
            );
          }

          return StreamBuilder<UserProfile?>(
            stream:
                _profileRepository.watchCurrentProfile(),
            builder: (
              context,
              snapshot,
            ) {
              if (snapshot.connectionState ==
                      ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child:
                      CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return const _SettingsError(
                  message:
                      'No se pudo cargar la información de tu cuenta.',
                );
              }

              final profile =
                  snapshot.data;

              if (profile == null) {
                return const _SettingsError(
                  message:
                      'No encontramos la información de tu cuenta.',
                );
              }

              return _buildSettings(
                context,
                profile,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSettings(
    BuildContext context,
    UserProfile profile,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final authUser =
        FirebaseAuth.instance.currentUser;

    final email =
        authUser?.email?.trim() ?? '';

    final emailVerified =
        authUser?.emailVerified ?? false;

    final usesPassword =
        _securityRepository
            .usesPasswordProvider;

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final contentWidth =
            constraints.maxWidth >
                    _settingsMaxWidth
                ? _settingsMaxWidth
                : constraints.maxWidth;

        final horizontalPadding =
            constraints.maxWidth < 380
                ? 12.0
                : constraints.maxWidth < 600
                    ? 16.0
                    : 22.0;

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: ListView(
              physics:
                  const BouncingScrollPhysics(),
              padding:
                  EdgeInsets.fromLTRB(
                horizontalPadding,
                12,
                horizontalPadding,
                36,
              ),
              children: [
                _SecurityHeader(
                  emailVerified:
                      emailVerified,
                ),

                const SizedBox(
                  height: 28,
                ),

                const _SettingsSectionTitle(
                  title: 'CUENTA',
                ),

                const SizedBox(
                  height: 12,
                ),

                _SettingsCard(
                  children: [
                    _SettingsRow(
                      icon:
                          CupertinoIcons.mail,
                      title:
                          'Correo electrónico',
                      value:
                          _maskEmail(email),
                      badge: emailVerified
                          ? 'Verificado'
                          : 'Sin verificar',
                      onTap: usesPassword
                          ? _changeEmail
                          : null,
                    ),

                    _SettingsDivider(
                      colors: colors,
                    ),

                    _SettingsRow(
                      icon:
                          CupertinoIcons.phone,
                      title:
                          'Teléfono',
                      value: _maskPhone(
                        profile.phone,
                      ),
                      onTap: () {
                        _changePhone(
                          profile,
                        );
                      },
                    ),
                  ],
                ),

                if (!usesPassword) ...[
                  const SizedBox(
                    height: 10,
                  ),
                  _InformationNotice(
                    icon: CupertinoIcons
                        .info_circle_fill,
                    message:
                        'Esta cuenta utiliza un proveedor externo para iniciar sesión. Algunos cambios de seguridad deben realizarse con ese proveedor.',
                  ),
                ],

                const SizedBox(
                  height: 28,
                ),

                const _SettingsSectionTitle(
                  title: 'SEGURIDAD',
                ),

                const SizedBox(
                  height: 12,
                ),

                _SettingsCard(
                  children: [
                    _SettingsRow(
                      icon:
                          CupertinoIcons.lock,
                      title:
                          'Contraseña',
                      value:
                          '••••••••••',
                      subtitle: usesPassword
                          ? 'Cambiar contraseña'
                          : 'Administrada por tu proveedor',
                      onTap: usesPassword
                          ? _changePassword
                          : null,
                    ),

                    if (usesPassword) ...[
                      _SettingsDivider(
                        colors: colors,
                      ),
                      _SettingsRow(
                        icon: CupertinoIcons
                            .lock_rotation,
                        title:
                            'Recuperar contraseña',
                        value:
                            'Enviar enlace',
                        subtitle:
                            'Al correo actual',
                        onTap:
                            _sendPasswordReset,
                      ),
                    ],
                  ],
                ),

                const SizedBox(
                  height: 10,
                ),

                const _InformationNotice(
                  icon:
                      CupertinoIcons.shield_fill,
                  message:
                      'CanchaYA nunca guarda tu contraseña en Firestore. Las operaciones sensibles son verificadas directamente por Firebase Authentication.',
                ),

                const SizedBox(
                  height: 28,
                ),

                const _SettingsSectionTitle(
                  title: 'APARIENCIA',
                ),

                const SizedBox(
                  height: 12,
                ),

                AnimatedBuilder(
                  animation:
                      widget.themeController,
                  builder: (
                    context,
                    _,
                  ) {
                    return _AppearanceCard(
                      isDark: widget
                          .themeController
                          .isDarkMode,
                      onLight: () {
                        widget
                            .themeController
                            .setLightMode();
                      },
                      onDark: () {
                        widget
                            .themeController
                            .setDarkMode();
                      },
                    );
                  },
                ),

                const SizedBox(
                  height: 28,
                ),

                const _SettingsSectionTitle(
                  title: 'PRIVACIDAD',
                ),

                const SizedBox(
                  height: 12,
                ),

                _SettingsCard(
                  children: [
                    _SettingsRow(
                      icon: CupertinoIcons.lock_shield,
                      title: 'Aviso de privacidad',
                      value: 'Ver',
                      subtitle: 'Qué datos guardamos y para qué',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PrivacyNoticeScreen(),
                        ),
                      ),
                    ),
                    _SettingsDivider(
                      colors: colors,
                    ),
                    _SettingsRow(
                      icon: CupertinoIcons.trash,
                      title: 'Eliminar cuenta',
                      value: 'Eliminar',
                      subtitle: 'Borra tu cuenta y tus datos',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DeleteAccountScreen(),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                  height: 28,
                ),

                const _SettingsSectionTitle(
                  title: 'SESIÓN',
                ),

                const SizedBox(
                  height: 12,
                ),

                OutlinedButton.icon(
                  style:
                      OutlinedButton.styleFrom(
                    minimumSize:
                        const Size.fromHeight(
                      52,
                    ),
                    foregroundColor:
                        colors.error,
                    side: BorderSide(
                      color: colors.error
                          .withValues(
                        alpha: 0.42,
                      ),
                    ),
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),
                  ),
                  onPressed: _signOut,
                  icon: const Icon(
                    CupertinoIcons
                        .square_arrow_right,
                    size: 19,
                  ),
                  label: const Text(
                    'Cerrar sesión',
                    style: TextStyle(
                      fontWeight:
                          FontWeight.w800,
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
