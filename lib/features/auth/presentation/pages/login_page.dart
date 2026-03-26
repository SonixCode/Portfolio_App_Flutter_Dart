import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/constants.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/providers/auth_provider.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authNotifier = ref.read(authStateProvider.notifier);
    authNotifier.setLoading(true);

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      final email = _emailController.text;

      late User user;
      if (email == AppStrings.demoWorkerEmail ||
          email == 'worker@test.de') {
        user = User(
          uid: 'worker-001',
          email: email,
          displayName: 'John Müller',
          role: UserRole.worker,
          teamIds: ['team-001'],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else if (email == AppStrings.demoAdminEmail ||
          email == 'admin@test.de') {
        user = User(
          uid: 'admin-001',
          email: email,
          displayName: 'Admin User',
          role: UserRole.admin,
          teamIds: ['team-001'],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else {
        throw 'Demo-Nutzer nicht gefunden. Verwende:\n${AppStrings.demoWorkerEmail} (Worker)\n${AppStrings.demoAdminEmail} (Admin)';
      }

      authNotifier.setUser(user);
      authNotifier.setError(null);

      if (mounted) {
        context.go('/dashboard');
      }
    } catch (e) {
      authNotifier.setError(e.toString());
    } finally {
      authNotifier.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.loginTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.business, size: 80, color: Colors.green[700]),
                        const SizedBox(height: 16),
                        Text(
                          'OpsPilot',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Operations Management System',
                          style: Theme.of(context).textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Error Message
                  if (authState.error != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        authState.error!,
                        style: TextStyle(color: Colors.red[900], fontSize: 12),
                      ),
                    ),
                  if (authState.error != null) const SizedBox(height: 16),

                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.emailHint,
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: Validators.validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !authState.isLoading,
                  ),
                  const SizedBox(height: 16),

                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.passwordHint,
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: Validators.validatePassword,
                    obscureText: true,
                    enabled: !authState.isLoading,
                  ),
                  const SizedBox(height: 24),

                  // Login Button
                  FilledButton(
                    onPressed: authState.isLoading ? null : _handleLogin,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: authState.isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Text(AppStrings.loginButton),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Demo Credentials
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Demo-Zugang:',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Worker:\n${AppStrings.demoWorkerEmail}\nPassword: Demo@123456',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Admin:\n${AppStrings.demoAdminEmail}\nPassword: Demo@123456',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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
