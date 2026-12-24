import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/responsive_helper.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../routes/route_names.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/primary_button.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).register(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (success && mounted) {
      context.go(RouteNames.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    Widget formCard = Card(
      elevation: isDesktop ? 2 : 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_add_outlined, color: AppColors.primaryPurple, size: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.createAccount,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryText),
              ),
              const SizedBox(height: 24),
              if (authState.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.expense.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.expense.withOpacity(0.3)),
                  ),
                  child: Text(
                    authState.errorMessage!,
                    style: const TextStyle(color: AppColors.expense, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              CustomTextField(
                label: AppStrings.fullName,
                hint: 'Enter your full name',
                controller: _nameController,
                validator: (val) => Validators.required(val, 'Full name'),
                prefixIcon: const Icon(Icons.person_outline, color: AppColors.secondaryText, size: 20),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: AppStrings.email,
                hint: 'Enter your email',
                controller: _emailController,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined, color: AppColors.secondaryText, size: 20),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: AppStrings.password,
                hint: 'Create a password',
                controller: _passwordController,
                obscureText: _obscurePassword,
                validator: Validators.password,
                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.secondaryText, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppColors.secondaryText,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: AppStrings.confirmPassword,
                hint: 'Confirm your password',
                controller: _confirmPasswordController,
                obscureText: _obscurePassword,
                validator: (val) => Validators.confirmPassword(val, _passwordController.text),
                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.secondaryText, size: 20),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: AppStrings.register,
                isLoading: authState.status == AuthStatus.authenticating,
                onPressed: _handleRegister,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? ', style: TextStyle(fontSize: 13, color: AppColors.secondaryText)),
                  GestureDetector(
                    onTap: () => context.go(RouteNames.login),
                    child: const Text(
                      AppStrings.login,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryPurple),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: SizedBox(
            width: isDesktop ? 460 : double.infinity,
            child: formCard,
          ),
        ),
      ),
    );
  }
}
