import 'dart:math';

class PasswordGenerator {
  static String generate([int length = 16]) {
    const uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const lowercase = 'abcdefghijklmnopqrstuvwxyz';
    const numbers = '0123456789';
    const symbols = '!@#\$%^&*()-_=+';

    final random = Random.secure();
    
    // Ensure at least one character from each pool
    String result = '';
    result += uppercase[random.nextInt(uppercase.length)];
    result += lowercase[random.nextInt(lowercase.length)];
    result += numbers[random.nextInt(numbers.length)];
    result += symbols[random.nextInt(symbols.length)];

    final allChars = uppercase + lowercase + numbers + symbols;

    for (int i = 4; i < length; i++) {
      result += allChars[random.nextInt(allChars.length)];
    }

    // Shuffle the result
    final chars = result.split('');
    chars.shuffle(random);
    return chars.join('');
  }
}
