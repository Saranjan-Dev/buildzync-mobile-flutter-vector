import 'package:flutter/foundation.dart';

/// Immutable monetary value object storing LKR minor units (cents) as [BigInt].
///
/// Follows the BuildZync v2.4 JSON contract: amounts are serialized as decimal
/// integer strings (e.g. `"34000000"` represents LKR 340,000.00). Floating-point
/// arithmetic is intentionally disallowed for contract figures.
@immutable
final class Money implements Comparable<Money> {
  const Money(this.minorUnits, {this.currencyCode = 'LKR'});

  final BigInt minorUnits;
  final String currencyCode;

  static final BigInt _centsPerUnit = BigInt.from(100);

  factory Money.zero({String currencyCode = 'LKR'}) =>
      Money(BigInt.zero, currencyCode: currencyCode);

  factory Money.fromMinorUnits(int minorUnits, {String currencyCode = 'LKR'}) =>
      Money(BigInt.from(minorUnits), currencyCode: currencyCode);

  factory Money.fromMajorUnits(int majorUnits, {String currencyCode = 'LKR'}) =>
      Money(
        BigInt.from(majorUnits) * _centsPerUnit,
        currencyCode: currencyCode,
      );

  /// Parses an API v2.4 minor-unit JSON value (decimal string or integer).
  factory Money.fromJson(Object? json, {String currencyCode = 'LKR'}) {
    if (json is BigInt) {
      return Money(json, currencyCode: currencyCode);
    }
    if (json is int) {
      return Money(BigInt.from(json), currencyCode: currencyCode);
    }
    if (json is String) {
      final trimmed = json.trim();
      final parsed = BigInt.tryParse(trimmed);
      if (parsed != null) {
        return Money(parsed, currencyCode: currencyCode);
      }
    }
    throw FormatException(
      'Invalid Money minor-units JSON value: $json (${json.runtimeType})',
    );
  }

  /// Parses a nullable API minor-unit value, preserving `null` (e.g. unpriced
  /// quotation line items where `null` must never be coerced to `0`).
  static Money? tryFromJson(Object? json, {String currencyCode = 'LKR'}) {
    if (json == null) return null;
    return Money.fromJson(json, currencyCode: currencyCode);
  }

  /// Serializes as a decimal integer string per the API v2.4 Money contract.
  String toJson() => minorUnits.toString();

  bool get isZero => minorUnits == BigInt.zero;
  bool get isPositive => minorUnits > BigInt.zero;
  bool get isNegative => minorUnits < BigInt.zero;

  BigInt get wholeMajorUnits => minorUnits ~/ _centsPerUnit;
  int get remainderCents => (minorUnits % _centsPerUnit).toInt().abs();

  /// Converts to major-unit double solely for compact display formatting.
  double toDisplayMajorDouble() => minorUnits.toDouble() / 100.0;

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(minorUnits + other.minorUnits, currencyCode: currencyCode);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(minorUnits - other.minorUnits, currencyCode: currencyCode);
  }

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  void _assertSameCurrency(Money other) {
    if (currencyCode != other.currencyCode) {
      throw ArgumentError(
        'Currency mismatch: cannot combine $currencyCode with ${other.currencyCode}',
      );
    }
  }

  @override
  int compareTo(Money other) {
    _assertSameCurrency(other);
    return minorUnits.compareTo(other.minorUnits);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Money &&
          runtimeType == other.runtimeType &&
          minorUnits == other.minorUnits &&
          currencyCode == other.currencyCode;

  @override
  int get hashCode => Object.hash(minorUnits, currencyCode);

  @override
  String toString() => '$currencyCode ${minorUnits.toString()} minor';
}
