import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'password_generator.dart';

class IronKeyScreen extends StatefulWidget {
  const IronKeyScreen({super.key});

  @override
  State<IronKeyScreen> createState() => _IronKeyScreenState();
}

class _IronKeyScreenState extends State<IronKeyScreen> {
  // ── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController _passwordController = TextEditingController();

  // ── State variables ───────────────────────────────────────────────────────
  bool isEditable = true;
  PasswordType passwordSelectedType = PasswordType.pin;
  PasswordComplexity selectedComplexity = PasswordComplexity.medium;

  int passwordLength = 10;

  bool includeUppercase = true;
  bool includeLowercase = true;
  bool includeNumbers = true;
  bool includeSymbols = false;

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      setState(() {});
    });
    passwordLength = selectedComplexity.minLength;
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  void copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Senha copiada!')),
    );
  }

  void generatePassword() {
    late final PasswordGenerator generator;

    switch (passwordSelectedType) {
      case PasswordType.pin:
        generator = PinPasswordGenerator();
        break;
      case PasswordType.standard:
        generator = StandardPasswordGenerator(
          includeUppercase: includeUppercase,
          includeLowercase: includeLowercase,
          includeNumbers: includeNumbers,
          includeSymbols: includeSymbols,
        );
        break;
    }

    final result = generator.generate(passwordLength);
    setState(() {
      _passwordController.text = result;
    });
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // ── Avatar ───────────────────────────────────────────
                    const SizedBox(height: 16),
                    ClipOval(
                      child: SizedBox(
                        width: 150,
                        height: 150,
                        child: Image.asset(
                          'assets/images/free-ironman-icon-svg-download-png-28699.webp',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Title ────────────────────────────────────────────
                    Text(
                      'Senhas seguras',
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 24,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Password field ───────────────────────────────────
                    TextField(
                      controller: _passwordController,
                      enabled: isEditable,
                      maxLength: selectedComplexity.maxLength,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: _passwordController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  copyPassword(_passwordController.text);
                                },
                                icon: const Icon(Icons.copy),
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Password type radio buttons ───────────────────────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Tipo de senha',
                        style: TextStyle(color: colorScheme.onSurface),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<PasswordType>(
                            value: PasswordType.pin,
                            groupValue: passwordSelectedType,
                            title: const Text('PIN'),
                            onChanged: (value) {
                              setState(() {
                                passwordSelectedType = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<PasswordType>(
                            value: PasswordType.standard,
                            groupValue: passwordSelectedType,
                            title: const Text('Senha padrão'),
                            onChanged: (value) {
                              setState(() {
                                passwordSelectedType = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Divider(color: colorScheme.outline),

                    // ── Editable switch ───────────────────────────────────
                    Row(
                      children: [
                        Icon(isEditable ? Icons.lock_open : Icons.lock),
                        const SizedBox(width: 8),
                        const Expanded(child: Text('Permite editar senha?')),
                        Switch(
                          value: isEditable,
                          onChanged: (value) {
                            setState(() {
                              isEditable = value;
                            });
                          },
                        ),
                      ],
                    ),
                    Divider(color: colorScheme.outline),

                    // ── Conditional fields shown only when editable ───────
                    if (isEditable) ...[
                      const SizedBox(height: 20),

                      // Complexity dropdown
                      DropdownButtonFormField<PasswordComplexity>(
                        value: selectedComplexity,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Complexidade da senha',
                          border: OutlineInputBorder(),
                        ),
                        items: PasswordComplexity.values.map((complexity) {
                          return DropdownMenuItem(
                            value: complexity,
                            child: Text(complexity.title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedComplexity = value!;
                            // Clamp current length to new complexity range
                            if (passwordLength < selectedComplexity.minLength) {
                              passwordLength = selectedComplexity.minLength;
                            } else if (passwordLength >
                                selectedComplexity.maxLength) {
                              passwordLength = selectedComplexity.maxLength;
                            }
                            // Trim password if too long
                            if (_passwordController.text.length >
                                selectedComplexity.maxLength) {
                              _passwordController.text = _passwordController
                                  .text
                                  .substring(0, selectedComplexity.maxLength);
                            }
                          });
                        },
                      ),

                      // Slider
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Tamanho da senha $passwordLength',
                          style: TextStyle(color: colorScheme.onSurface),
                        ),
                      ),
                      Slider(
                        value: passwordLength.toDouble(),
                        min: selectedComplexity.minLength.toDouble(),
                        max: selectedComplexity.maxLength.toDouble(),
                        divisions: selectedComplexity.maxLength -
                            selectedComplexity.minLength,
                        onChanged: (value) {
                          setState(() {
                            passwordLength = value.toInt();
                            if (_passwordController.text.length >
                                value.toInt()) {
                              _passwordController.text = _passwordController
                                  .text
                                  .substring(0, value.toInt());
                            }
                          });
                        },
                      ),

                      // Checkboxes only for standard password type
                      if (passwordSelectedType == PasswordType.standard) ...[
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: includeUppercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeUppercase = value ?? false;
                                  });
                                },
                                title: const Text('Maiúsculas'),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: includeLowercase,
                                onChanged: (value) {
                                  setState(() {
                                    includeLowercase = value ?? false;
                                  });
                                },
                                title: const Text('Minúsculas'),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: includeNumbers,
                                onChanged: (value) {
                                  setState(() {
                                    includeNumbers = value ?? false;
                                  });
                                },
                                title: const Text('Números'),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                            Expanded(
                              child: CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: includeSymbols,
                                onChanged: (value) {
                                  setState(() {
                                    includeSymbols = value ?? false;
                                  });
                                },
                                title: const Text('Símbolos'),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // ── Generate button pinned at bottom ─────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: generatePassword,
                  child: const Text('Gerar senha'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
