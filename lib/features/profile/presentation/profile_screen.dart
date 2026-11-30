import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../auth/domain/user_role.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/register_screen.dart';
import '../../teams/data/team_repository.dart';
import '../../teams/domain/team_models.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';
import 'edit_profile_screen.dart';

part 'profile_screen_parts.dart';

const Color _canchaGreen = Color(0xFF0E9F57);

const double _profileMaxWidth = 720;

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi perfil',
        ),
      ),
      body: Firebase.apps.isEmpty
          ? _buildLoggedOutProfile(
              context,
              firebaseAvailable: false,
            )
          : StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final user = snapshot.data;

                if (user == null) {
                  return _buildLoggedOutProfile(
                    context,
                    firebaseAvailable: true,
                  );
                }

                return _AuthenticatedProfile(
                  user: user,
                );
              },
            ),
    );
  }

  Widget _buildLoggedOutProfile(
    BuildContext context, {
    required bool firebaseAvailable,
  }) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (
        context,
        constraints,
      ) {
        final contentWidth =
            constraints.maxWidth > _profileMaxWidth
                ? _profileMaxWidth
                : constraints.maxWidth;

        return Center(
          child: SizedBox(
            width: contentWidth,
            child: ListView(
              padding: const EdgeInsets.all(
                20,
              ),
              children: [
                Text(
                  'Tu identidad deportiva dentro de CanchaYA.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(
                  height: 24,
                ),
                Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(
                      24,
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 44,
                          backgroundColor:
                              colors.primaryContainer,
                          child: Icon(
                            CupertinoIcons.person_fill,
                            size: 42,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(
                          height: 18,
                        ),
                        Text(
                          'Tu perfil CanchaYA',
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        const Text(
                          'Inicia sesión para consultar tu perfil deportivo.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(
                          height: 24,
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: firebaseAvailable
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const LoginScreen(),
                                      ),
                                    );
                                  }
                                : null,
                            icon: const Icon(
                              CupertinoIcons.arrow_right_circle,
                            ),
                            label: const Text(
                              'Iniciar sesión',
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: firebaseAvailable
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const RegisterScreen(),
                                      ),
                                    );
                                  }
                                : null,
                            icon: const Icon(
                              CupertinoIcons.person_add,
                            ),
                            label: const Text(
                              'Crear cuenta',
                            ),
                          ),
                        ),
                      ],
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
