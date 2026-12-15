import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/photo_source.dart';
import '../../../domain/models/profile.dart';
import '../../../routing/routes.dart';
import '../view_models/sign_up_view_model.dart';
import 'phone_input_formatter.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key, required this.viewModel});

  final SignUpViewModel viewModel;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  Role? _role;
  bool _passwordVisible = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<PhotoSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Câmera'),
              onTap: () => Navigator.pop(context, PhotoSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeria'),
              onTap: () => Navigator.pop(context, PhotoSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await widget.viewModel.pickPhoto(source);
  }

  Future<void> _submit() async {
    final role = _role;
    setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
    if (!_formKey.currentState!.validate() || role == null) return;
    TextInput.finishAutofillContext();
    final created = await widget.viewModel.signUp(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      role: role,
    );
    if (created && mounted) context.go(confirmEmailPath);
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    return Scaffold(
      appBar: AppBar(title: const Text('Criar conta')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) => Form(
                  key: _formKey,
                  autovalidateMode: _autovalidateMode,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nome',
                            counterText: '',
                          ),
                          maxLength: 80,
                          autofillHints: const [AutofillHints.name],
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: viewModel.validateName,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'E-mail',
                            counterText: '',
                          ),
                          maxLength: 254,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          validator: viewModel.validateEmail,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Senha',
                            counterText: '',
                            suffixIcon: IconButton(
                              tooltip: _passwordVisible
                                  ? 'Esconder senha'
                                  : 'Mostrar senha',
                              icon: Icon(
                                _passwordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible,
                              ),
                            ),
                          ),
                          maxLength: 72,
                          obscureText: !_passwordVisible,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.next,
                          validator: viewModel.validatePassword,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Telefone',
                            hintText: '(11) 91234-5678',
                          ),
                          keyboardType: TextInputType.phone,
                          autofillHints: const [
                            AutofillHints.telephoneNumberNational,
                          ],
                          inputFormatters: [PhoneInputFormatter()],
                          textInputAction: TextInputAction.done,
                          validator: viewModel.validatePhone,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Foto',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              foregroundImage: switch (viewModel.photo) {
                                final photo? => MemoryImage(photo),
                                null => null,
                              },
                              child: const Icon(Icons.person),
                            ),
                            const SizedBox(width: 16),
                            TextButton(
                              onPressed: _choosePhoto,
                              child: const Text('Escolher foto'),
                            ),
                          ],
                        ),
                        if (viewModel.photoError case final error?)
                          Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        const SizedBox(height: 16),
                        FormField<Role>(
                          validator: (_) => viewModel.validateRole(_role),
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Perfil',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              RadioGroup<Role>(
                                groupValue: _role,
                                onChanged: (role) {
                                  setState(() => _role = role);
                                  field.didChange(role);
                                },
                                child: const Column(
                                  children: [
                                    RadioListTile<Role>(
                                      value: Role.manager,
                                      title: Text('Gestor de campo'),
                                    ),
                                    RadioListTile<Role>(
                                      value: Role.renter,
                                      title: Text('Locatário'),
                                    ),
                                  ],
                                ),
                              ),
                              if (field.errorText case final error?)
                                Text(
                                  error,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (viewModel.errorMessage case final message?) ...[
                          const SizedBox(height: 16),
                          Text(
                            message,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: viewModel.submitting ? null : _submit,
                          child: const Text('Criar conta'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
