const maxSafeInteger = 9007199254740991;

void checkInteger(int value, String name, {int min = -maxSafeInteger}) {
  if (value < min || value > maxSafeInteger) {
    throw ArgumentError.value(
      value,
      name,
      'Outside the portable integer range',
    );
  }
}

void checkLabel(String value, String name) {
  if (value.trim().isEmpty) {
    throw ArgumentError.value(value, name, 'Must not be blank');
  }
}

int checkedAmount(BigInt value) {
  if (value.abs() > BigInt.from(maxSafeInteger)) {
    throw ArgumentError('Calculated amount exceeds the portable integer range');
  }
  return value.toInt();
}
