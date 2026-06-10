/// Storage-agnostic clothing taxonomy schema.
///
/// Pure Dart (no Flutter imports) so it stays unit-testable and portable: the
/// same models are used whether the catalog is a Dart `const` (today) or later
/// hydrated from a Firestore `clothing_types` collection.
///
/// Design notes:
/// - Every field has a STABLE snake_case [ClothingField.key]. Measurements are
///   persisted keyed by this id (NOT by the English label) so changing/adding
///   a language never breaks stored data.
/// - Display labels live here as [LocalizedText] (en/ur) rather than in ARB, so
///   the taxonomy is self-contained and Firestore-portable.
library;

enum FieldKind { measurement, choice, boolean, notes }

/// A label available in English and Urdu. Falls back to English for an unknown
/// language code (or when the Urdu value is missing).
class LocalizedText {
  final String en;
  final String ur;

  const LocalizedText({required this.en, required this.ur});

  String resolve(String langCode) => langCode == 'ur' && ur.isNotEmpty ? ur : en;

  factory LocalizedText.fromMap(Map<String, dynamic> m) => LocalizedText(
        en: (m['en'] ?? '').toString(),
        ur: (m['ur'] ?? m['en'] ?? '').toString(),
      );

  Map<String, dynamic> toMap() => {'en': en, 'ur': ur};
}

/// One selectable option for a [FieldKind.choice] field. [value] is the stable
/// stored identifier; [label] is what the tailor sees.
class ChoiceOption {
  final String value;
  final LocalizedText label;

  const ChoiceOption({required this.value, required this.label});
}

/// A single configurable field on a clothing type. Use the named constructors;
/// they set [kind] and keep the irrelevant properties null/empty.
class ClothingField {
  final String key; // stable snake_case id — used as the stored map key
  final LocalizedText label;
  final FieldKind kind;
  final String? unit; // measurement only, e.g. "inch"
  final double? defaultValue; // measurement only
  final bool optional; // false => required
  final List<ChoiceOption> options; // choice only
  final bool defaultBool; // boolean only

  const ClothingField.measurement({
    required this.key,
    required this.label,
    this.unit = 'inch',
    this.defaultValue,
    this.optional = true,
  })  : kind = FieldKind.measurement,
        options = const [],
        defaultBool = false;

  const ClothingField.choice({
    required this.key,
    required this.label,
    required this.options,
    this.optional = true,
  })  : kind = FieldKind.choice,
        unit = null,
        defaultValue = null,
        defaultBool = false;

  const ClothingField.boolean({
    required this.key,
    required this.label,
    this.defaultBool = false,
  })  : kind = FieldKind.boolean,
        unit = null,
        defaultValue = null,
        options = const [],
        optional = true;

  const ClothingField.notes({
    required this.key,
    required this.label,
  })  : kind = FieldKind.notes,
        unit = null,
        defaultValue = null,
        options = const [],
        optional = true,
        defaultBool = false;
}

/// A clothing type (e.g. Shalwar Kameez). [key] is globally unique across
/// categories (e.g. `kurta` vs `kurta_kids`) so it alone identifies the schema.
class ClothingType {
  final String key;
  final LocalizedText name;
  final String categoryKey; // "men" | "women" | "kids"
  final List<ClothingField> fields;

  const ClothingType({
    required this.key,
    required this.name,
    required this.categoryKey,
    required this.fields,
  });

  List<ClothingField> get measurementFields =>
      fields.where((f) => f.kind == FieldKind.measurement).toList();
  List<ClothingField> get choiceFields =>
      fields.where((f) => f.kind == FieldKind.choice).toList();
  List<ClothingField> get booleanFields =>
      fields.where((f) => f.kind == FieldKind.boolean).toList();
  List<ClothingField> get notesFields =>
      fields.where((f) => f.kind == FieldKind.notes).toList();
}

/// A top-level grouping (men / women / kids).
class ClothingCategory {
  final String key;
  final LocalizedText name;
  final List<ClothingType> types;

  const ClothingCategory({
    required this.key,
    required this.name,
    required this.types,
  });
}
