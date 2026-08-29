import 'package:flutter/foundation.dart';

import 'receipt_item.dart';
import 'receipt_code.dart';
import 'receipt_metadata.dart';
import 'receipt_section.dart';
import 'receipt_total.dart';
import 'validation.dart';

/// An immutable receipt document, independent of presentation and transport.
///
/// Contains line items, totals, metadata rows, and optional header/footer text.
/// Collections are snapshotted on construction to prevent external mutations.
@immutable
final class Receipt {
  /// Creates an immutable [Receipt].
  ///
  /// Snapshots [items], [totals], [metadata], and [sections] into unmodifiable
  /// lists, and calculates the [subtotal] from the purchased line amounts.
  Receipt({
    this.title,
    this.subtitle,
    this.footer,
    this.code,
    List<ReceiptItem> items = const [],
    List<ReceiptTotal> totals = const [],
    List<ReceiptMetadata> metadata = const [],
    List<ReceiptSection> sections = const [],
  }) : items = List.unmodifiable(items),
       totals = List.unmodifiable(totals),
       metadata = List.unmodifiable(metadata),
       sections = List.unmodifiable(sections),
       subtotal = checkedAmount(
         items.fold<BigInt>(
           BigInt.zero,
           (sum, item) => sum + BigInt.from(item.amount),
         ),
       );

  /// Optional merchant or document heading (e.g. "COFFEE ROASTERS").
  final String? title;

  /// Optional merchant detail or order info below the heading (e.g. "Order #1042").
  final String? subtitle;

  /// Optional closing message or return policy at the bottom.
  final String? footer;

  /// Optional scannable ticket, coupon or transaction code.
  final ReceiptCode? code;

  /// Purchased lines. Each item contributes to [subtotal].
  final List<ReceiptItem> items;

  /// Caller-owned summary, tax, fee, discount, and grand-total rows.
  final List<ReceiptTotal> totals;

  /// Payment or order metadata details shown below totals.
  final List<ReceiptMetadata> metadata;

  /// Additional structured sections between line items and totals.
  final List<ReceiptSection> sections;

  /// Sum of rounded line amounts in minor units; not an automatically displayed total.
  final int subtotal;

  /// Returns a copy of this receipt with the given fields replaced.
  Receipt copyWith({
    String? title,
    String? subtitle,
    String? footer,
    ReceiptCode? code,
    bool clearCode = false,
    List<ReceiptItem>? items,
    List<ReceiptTotal>? totals,
    List<ReceiptMetadata>? metadata,
    List<ReceiptSection>? sections,
  }) => Receipt(
    title: title ?? this.title,
    subtitle: subtitle ?? this.subtitle,
    footer: footer ?? this.footer,
    code: clearCode ? null : code ?? this.code,
    items: items ?? this.items,
    totals: totals ?? this.totals,
    metadata: metadata ?? this.metadata,
    sections: sections ?? this.sections,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Receipt &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          subtitle == other.subtitle &&
          footer == other.footer &&
          code == other.code &&
          listEquals(items, other.items) &&
          listEquals(totals, other.totals) &&
          listEquals(metadata, other.metadata) &&
          listEquals(sections, other.sections);

  @override
  int get hashCode => Object.hash(
    title,
    subtitle,
    footer,
    code,
    Object.hashAll(items),
    Object.hashAll(totals),
    Object.hashAll(metadata),
    Object.hashAll(sections),
  );

  @override
  String toString() =>
      'Receipt(title: $title, items: ${items.length}, subtotal: $subtotal, totals: ${totals.length})';
}
