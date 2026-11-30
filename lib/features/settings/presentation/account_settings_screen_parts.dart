part of 'account_settings_screen.dart';

// Widgets de apoyo de la pantalla, separados para que el archivo
// principal sea más fácil de leer. Comparten la misma biblioteca,
// así que lo privado (_) sigue siendo visible entre ambos.

class _SecurityHeader
    extends StatelessWidget {
  const _SecurityHeader({
    required this.emailVerified,
  });

  final bool emailVerified;

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration:
          BoxDecoration(
        color: colors.surface,
        borderRadius:
            BorderRadius.circular(
          20,
        ),
        border: Border.all(
          color:
              colors.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration:
                BoxDecoration(
              color: _settingsGreen
                  .withValues(
                alpha: 0.11,
              ),
              borderRadius:
                  BorderRadius.circular(
                15,
              ),
            ),
            child: const Icon(
              CupertinoIcons
                  .shield_lefthalf_fill,
              color:
                  _settingsGreen,
              size: 24,
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Cuenta y seguridad',
                  style: theme
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                        fontWeight:
                            FontWeight.w900,
                      ),
                ),

                const SizedBox(
                  height: 5,
                ),

                Text(
                  'Administra tus datos privados y credenciales de acceso.',
                  style: theme
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color: colors
                            .onSurfaceVariant,
                      ),
                ),

                const SizedBox(
                  height: 10,
                ),

                Row(
                  children: [
                    Icon(
                      emailVerified
                          ? CupertinoIcons
                              .check_mark_circled_solid
                          : CupertinoIcons
                              .exclamationmark_circle,
                      color: emailVerified
                          ? _settingsGreen
                          : colors
                              .onSurfaceVariant,
                      size: 16,
                    ),

                    const SizedBox(
                      width: 6,
                    ),

                    Flexible(
                      child: Text(
                        emailVerified
                            ? 'Correo verificado'
                            : 'Correo pendiente de verificación',
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              fontWeight:
                                  FontWeight
                                      .w700,
                              color: emailVerified
                                  ? _settingsGreen
                                  : colors
                                      .onSurfaceVariant,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle
    extends StatelessWidget {
  const _SettingsSectionTitle({
    required this.title,
  });

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration:
              BoxDecoration(
            color:
                _settingsGreen,
            borderRadius:
                BorderRadius.circular(
              2,
            ),
          ),
        ),

        const SizedBox(
          width: 9,
        ),

        Expanded(
          child: Text(
            title,
            style:
                TextStyle(
              color: colors
                  .onSurfaceVariant,
              fontSize: 11.5,
              fontWeight:
                  FontWeight.w900,
              letterSpacing:
                  1.25,
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsCard
    extends StatelessWidget {
  const _SettingsCard({
    required this.children,
  });

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).colorScheme;

    return Container(
      decoration:
          BoxDecoration(
        color: colors.surface,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color:
              colors.outlineVariant,
        ),
      ),
      clipBehavior:
          Clip.antiAlias,
      child: Column(
        children: children,
      ),
    );
  }
}

class _SettingsDivider
    extends StatelessWidget {
  const _SettingsDivider({
    required this.colors,
  });

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 62,
      color:
          colors.outlineVariant,
    );
  }
}

class _SettingsRow
    extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.value,
    this.subtitle,
    this.badge,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;

  final String? subtitle;
  final String? badge;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Material(
      color:
          Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                    BoxDecoration(
                  color: _settingsGreen
                      .withValues(
                    alpha: 0.10,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    11,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color:
                      _settingsGreen,
                ),
              ),

              const SizedBox(
                width: 13,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight:
                                      FontWeight
                                          .w700,
                                ),
                          ),
                        ),

                        if (badge !=
                            null)
                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal:
                                  7,
                              vertical:
                                  3,
                            ),
                            decoration:
                                BoxDecoration(
                              color: _settingsGreen
                                  .withValues(
                                alpha:
                                    0.09,
                              ),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                100,
                              ),
                            ),
                            child:
                                Text(
                              badge!,
                              style:
                                  const TextStyle(
                                color:
                                    _settingsGreen,
                                fontSize:
                                    9.5,
                                fontWeight:
                                    FontWeight
                                        .w800,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    Text(
                      value,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style: theme
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                            color: colors
                                .onSurfaceVariant,
                            fontWeight:
                                FontWeight
                                    .w600,
                          ),
                    ),

                    if (subtitle !=
                        null) ...[
                      const SizedBox(
                        height: 2,
                      ),
                      Text(
                        subtitle!,
                        style: theme
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: colors
                                  .onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),

              if (onTap != null) ...[
                const SizedBox(
                  width: 8,
                ),
                Icon(
                  CupertinoIcons
                      .chevron_right,
                  size: 17,
                  color: colors
                      .onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InformationNotice
    extends StatelessWidget {
  const _InformationNotice({
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(
        13,
      ),
      decoration:
          BoxDecoration(
        color: _settingsGreen
            .withValues(
          alpha: 0.06,
        ),
        borderRadius:
            BorderRadius.circular(
          14,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color:
                _settingsGreen,
            size: 18,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: Text(
              message,
              style: theme
                  .textTheme
                  .bodySmall
                  ?.copyWith(
                    color: colors
                        .onSurfaceVariant,
                    height: 1.35,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceCard
    extends StatelessWidget {
  const _AppearanceCard({
    required this.isDark,
    required this.onLight,
    required this.onDark,
  });

  final bool isDark;

  final VoidCallback onLight;
  final VoidCallback onDark;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(
        8,
      ),
      decoration:
          BoxDecoration(
        color: colors.surface,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        border: Border.all(
          color:
              colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child:
                _AppearanceOption(
              icon:
                  CupertinoIcons.sun_max,
              label: 'Claro',
              selected: !isDark,
              onTap: onLight,
            ),
          ),

          const SizedBox(
            width: 8,
          ),

          Expanded(
            child:
                _AppearanceOption(
              icon:
                  CupertinoIcons.moon,
              label: 'Oscuro',
              selected: isDark,
              onTap: onDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppearanceOption
    extends StatelessWidget {
  const _AppearanceOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).colorScheme;

    return Material(
      color:
          Colors.transparent,
      borderRadius:
          BorderRadius.circular(
        14,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius:
            BorderRadius.circular(
          14,
        ),
        child: Container(
          padding:
              const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          decoration:
              BoxDecoration(
            color: selected
                ? _settingsGreen
                    .withValues(
                    alpha: 0.09,
                  )
                : Colors
                    .transparent,
            borderRadius:
                BorderRadius.circular(
              14,
            ),
            border: Border.all(
              color: selected
                  ? _settingsGreen
                      .withValues(
                      alpha: 0.45,
                    )
                  : Colors
                      .transparent,
            ),
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected
                    ? _settingsGreen
                    : colors
                        .onSurfaceVariant,
              ),

              const SizedBox(
                width: 8,
              ),

              Flexible(
                child: Text(
                  label,
                  style:
                      TextStyle(
                    color: selected
                        ? _settingsGreen
                        : colors
                            .onSurface,
                    fontWeight:
                        FontWeight
                            .w800,
                  ),
                ),
              ),

              if (selected) ...[
                const SizedBox(
                  width: 7,
                ),
                const Icon(
                  CupertinoIcons
                      .check_mark_circled_solid,
                  color:
                      _settingsGreen,
                  size: 16,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ChangeEmailDialog
    extends StatefulWidget {
  const _ChangeEmailDialog();

  @override
  State<_ChangeEmailDialog>
      createState() =>
          _ChangeEmailDialogState();
}

class _ChangeEmailDialogState
    extends State<_ChangeEmailDialog> {
  final _formKey =
      GlobalKey<FormState>();

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  bool _showPassword = false;

  @override
  void dispose() {
    _emailController.dispose();

    _passwordController.clear();
    _passwordController.dispose();

    super.dispose();
  }

  void _submit() {
    final valid =
        _formKey.currentState
                ?.validate() ??
            false;

    if (!valid) {
      return;
    }

    final result =
        _EmailChangeInput(
      newEmail:
          _emailController.text
              .trim(),
      currentPassword:
          _passwordController.text,
    );

    _passwordController.clear();

    Navigator.of(context).pop(
      result,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        CupertinoIcons.envelope,
        color:
            _settingsGreen,
        size: 32,
      ),
      title: const Text(
        'Cambiar correo',
        textAlign:
            TextAlign.center,
      ),
      content: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 420,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Text(
                'Por seguridad debes verificar tu identidad antes de solicitar el cambio.',
                textAlign:
                    TextAlign.center,
              ),

              const SizedBox(
                height: 18,
              ),

              TextFormField(
                controller:
                    _emailController,
                keyboardType:
                    TextInputType
                        .emailAddress,
                autocorrect: false,
                enableSuggestions:
                    false,
                autofillHints:
                    const [
                  AutofillHints
                      .newUsername,
                ],
                decoration:
                    const InputDecoration(
                  labelText:
                      'Nuevo correo',
                  prefixIcon:
                      Icon(
                    CupertinoIcons.mail,
                  ),
                ),
                validator: (
                  value,
                ) {
                  final email =
                      value
                              ?.trim() ??
                          '';

                  if (email.isEmpty) {
                    return 'Escribe el nuevo correo.';
                  }

                  if (!RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(email)) {
                    return 'Escribe un correo válido.';
                  }

                  return null;
                },
              ),

              const SizedBox(
                height: 14,
              ),

              TextFormField(
                controller:
                    _passwordController,
                obscureText:
                    !_showPassword,
                autocorrect: false,
                enableSuggestions:
                    false,
                autofillHints:
                    const [
                  AutofillHints
                      .password,
                ],
                decoration:
                    InputDecoration(
                  labelText:
                      'Contraseña actual',
                  prefixIcon:
                      const Icon(
                    CupertinoIcons
                        .lock,
                  ),
                  suffixIcon:
                      IconButton(
                    onPressed: () {
                      setState(() {
                        _showPassword =
                            !_showPassword;
                      });
                    },
                    icon: Icon(
                      _showPassword
                          ? CupertinoIcons
                              .eye_slash
                          : CupertinoIcons
                              .eye,
                    ),
                  ),
                ),
                validator: (
                  value,
                ) {
                  if (value == null ||
                      value.isEmpty) {
                    return 'Escribe tu contraseña actual.';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _passwordController
                .clear();

            Navigator.of(context)
                .pop();
          },
          child: const Text(
            'Cancelar',
          ),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(
            'Continuar',
          ),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog
    extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog>
      createState() =>
          _ChangePasswordDialogState();
}

class _ChangePasswordDialogState
    extends State<_ChangePasswordDialog> {
  final _formKey =
      GlobalKey<FormState>();

  final _currentController =
      TextEditingController();

  final _newController =
      TextEditingController();

  final _confirmController =
      TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;

  @override
  void dispose() {
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();

    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();

    super.dispose();
  }

  bool _hasValidStrength(
    String value,
  ) {
    return value.length >= 10 &&
        RegExp(r'[A-Z]')
            .hasMatch(value) &&
        RegExp(r'[a-z]')
            .hasMatch(value) &&
        RegExp(r'[0-9]')
            .hasMatch(value) &&
        RegExp(
          r'[!@#$%^&*(),.?":{}|<>_\-+=;:/\\\[\]~`]',
        ).hasMatch(value);
  }

  void _submit() {
    final valid =
        _formKey.currentState
                ?.validate() ??
            false;

    if (!valid) {
      return;
    }

    final result =
        _PasswordChangeInput(
      currentPassword:
          _currentController.text,
      newPassword:
          _newController.text,
    );

    _currentController.clear();
    _newController.clear();
    _confirmController.clear();

    Navigator.of(context).pop(
      result,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        CupertinoIcons.lock_shield,
        color:
            _settingsGreen,
        size: 32,
      ),
      title: const Text(
        'Cambiar contraseña',
        textAlign:
            TextAlign.center,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 420,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min,
              children: [
                const Text(
                  'Para proteger tu cuenta necesitamos verificar primero tu contraseña actual.',
                  textAlign:
                      TextAlign.center,
                ),

                const SizedBox(
                  height: 18,
                ),

                _PasswordField(
                  controller:
                      _currentController,
                  label:
                      'Contraseña actual',
                  visible:
                      _showCurrent,
                  onToggle: () {
                    setState(() {
                      _showCurrent =
                          !_showCurrent;
                    });
                  },
                  validator: (
                    value,
                  ) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Escribe tu contraseña actual.';
                    }

                    return null;
                  },
                ),

                const SizedBox(
                  height: 14,
                ),

                _PasswordField(
                  controller:
                      _newController,
                  label:
                      'Nueva contraseña',
                  visible:
                      _showNew,
                  onToggle: () {
                    setState(() {
                      _showNew =
                          !_showNew;
                    });
                  },
                  validator: (
                    value,
                  ) {
                    final password =
                        value ?? '';

                    if (!_hasValidStrength(
                      password,
                    )) {
                      return 'No cumple los requisitos de seguridad.';
                    }

                    return null;
                  },
                ),

                const SizedBox(
                  height: 8,
                ),

                const Align(
                  alignment:
                      Alignment.centerLeft,
                  child: Text(
                    '10+ caracteres, mayúscula, minúscula, número y símbolo.',
                    style: TextStyle(
                      fontSize: 11,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 14,
                ),

                _PasswordField(
                  controller:
                      _confirmController,
                  label:
                      'Confirmar contraseña',
                  visible:
                      _showConfirm,
                  onToggle: () {
                    setState(() {
                      _showConfirm =
                          !_showConfirm;
                    });
                  },
                  validator: (
                    value,
                  ) {
                    if (value !=
                        _newController
                            .text) {
                      return 'Las contraseñas no coinciden.';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _currentController
                .clear();

            _newController
                .clear();

            _confirmController
                .clear();

            Navigator.of(context)
                .pop();
          },
          child: const Text(
            'Cancelar',
          ),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(
            'Cambiar',
          ),
        ),
      ],
    );
  }
}

class _PasswordField
    extends StatelessWidget {
  const _PasswordField({
    required this.controller,
    required this.label,
    required this.visible,
    required this.onToggle,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;

  final bool visible;

  final VoidCallback onToggle;

  final String? Function(String?)
      validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: const [
        AutofillHints.password,
      ],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(
          CupertinoIcons.lock,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            visible
                ? CupertinoIcons.eye_slash
                : CupertinoIcons.eye,
          ),
        ),
      ),
    );
  }
}

class _ChangePhoneDialog
    extends StatefulWidget {
  const _ChangePhoneDialog({
    required this.currentPhone,
  });

  final String currentPhone;

  @override
  State<_ChangePhoneDialog>
      createState() =>
          _ChangePhoneDialogState();
}

class _ChangePhoneDialogState
    extends State<_ChangePhoneDialog> {
  late final TextEditingController
      _controller;

  final _formKey =
      GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _controller =
        TextEditingController(
      text: widget.currentPhone,
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  void _submit() {
    final valid =
        _formKey.currentState
                ?.validate() ??
            false;

    if (!valid) {
      return;
    }

    Navigator.of(context).pop(
      _controller.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: const Icon(
        CupertinoIcons.phone,
        color:
            _settingsGreen,
        size: 32,
      ),
      title: const Text(
        'Actualizar teléfono',
        textAlign:
            TextAlign.center,
      ),
      content: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(
            maxWidth: 420,
          ),
          child: Column(
            mainAxisSize:
                MainAxisSize.min,
            children: [
              const Text(
                'Este número se usa únicamente como información de contacto dentro de tu perfil.',
                textAlign:
                    TextAlign.center,
              ),

              const SizedBox(
                height: 18,
              ),

              TextFormField(
                controller:
                    _controller,
                keyboardType:
                    TextInputType.phone,
                autofillHints:
                    const [
                  AutofillHints
                      .telephoneNumber,
                ],
                decoration:
                    const InputDecoration(
                  labelText:
                      'Número de teléfono',
                  prefixIcon:
                      Icon(
                    CupertinoIcons.phone,
                  ),
                  helperText:
                      'Puedes dejarlo vacío para eliminarlo.',
                ),
                validator: (
                  value,
                ) {
                  final phone =
                      value
                              ?.trim() ??
                          '';

                  if (phone.isEmpty) {
                    return null;
                  }

                  if (!RegExp(
                    r'^[0-9+()\-\s]{7,24}$',
                  ).hasMatch(phone)) {
                    return 'Escribe un número válido.';
                  }

                  final digits =
                      phone.replaceAll(
                    RegExp(r'\D'),
                    '',
                  );

                  if (digits.length < 7 ||
                      digits.length >
                          15) {
                    return 'El número debe contener entre 7 y 15 dígitos.';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context)
                .pop();
          },
          child: const Text(
            'Cancelar',
          ),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(
            'Guardar',
          ),
        ),
      ],
    );
  }
}

class _SettingsError
    extends StatelessWidget {
  const _SettingsError({
    required this.message,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(
          maxWidth: 520,
        ),
        child: Padding(
          padding:
              const EdgeInsets.all(
            20,
          ),
          child: Container(
            padding:
                const EdgeInsets.all(
              18,
            ),
            decoration:
                BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surface,
              borderRadius:
                  BorderRadius.circular(
                18,
              ),
              border: Border.all(
                color: Theme.of(
                  context,
                )
                      .colorScheme
                      .outlineVariant,
              ),
            ),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Icon(
                  CupertinoIcons
                      .exclamationmark_triangle,
                ),

                const SizedBox(
                  width: 12,
                ),

                Expanded(
                  child: Text(
                    message,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailChangeInput {
  const _EmailChangeInput({
    required this.newEmail,
    required this.currentPassword,
  });

  final String newEmail;
  final String currentPassword;
}

class _PasswordChangeInput {
  const _PasswordChangeInput({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;
}
