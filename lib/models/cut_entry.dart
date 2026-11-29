/// One felling recorded on a parcel: trees and/or m³ on a day. The parcel's
/// Posekano totals are the sum of its entries.
class CutEntry {
  final int id;
  final int parcelId;
  final DateTime createdAt;
  final int trees;
  final double volume;
  final String? note;

  const CutEntry({
    this.id = 0,
    required this.parcelId,
    required this.createdAt,
    this.trees = 0,
    this.volume = 0,
    this.note,
  });

  CutEntry copyWith({
    DateTime? createdAt,
    int? trees,
    double? volume,
    String? note,
    bool clearNote = false,
  }) => CutEntry(
    id: id,
    parcelId: parcelId,
    createdAt: createdAt ?? this.createdAt,
    trees: trees ?? this.trees,
    volume: volume ?? this.volume,
    note: clearNote ? null : (note ?? this.note),
  );
}
