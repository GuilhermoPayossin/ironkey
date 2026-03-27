import 'dart:math';

// ── Enums ──────────────────────────────────────────────────────────────────

enum PasswordType { pin, standard }

enum PasswordComplexity {
  low(title: 'Baixa', minLength: 4, maxLength: 6),
  medium(title: 'Média', minLength: 6, maxLength: 10),
  high(title: 'Alta', minLength: 12, maxLength: 16);

  final String title;
  final int minLength;
  final int maxLength;

  const PasswordComplexity({
    required this.title,
    required this.minLength,
    required this.maxLength,
  });
}

// ── Interface ──────────────────────────────────────────────────────────────

abstract interface class PasswordGenerator {
  String generate(int length);
}

// ── Implementations ────────────────────────────────────────────────────────

class PinPasswordGenerator implements PasswordGenerator {
  @override
  String generate(int length) {
    const digits = '0123456789';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => digits[random.nextInt(digits.length)],
    ).join();
  }
}

class StandardPasswordGenerator implements PasswordGenerator {
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;

  StandardPasswordGenerator({
    this.includeUppercase = true,
    this.includeLowercase = true,
    this.includeNumbers = true,
    this.includeSymbols = false,
  });

  @override
  String generate(int length) {
    final buffer = StringBuffer();
    if (includeUppercase) buffer.write('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    if (includeLowercase) buffer.write('abcdefghijklmnopqrstuvwxyz');
    if (includeNumbers) buffer.write('0123456789');
    if (includeSymbols) buffer.write('!@#\$%&*()_-+=<>?');

    final chars = buffer.toString();
    if (chars.isEmpty) return '';

    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
