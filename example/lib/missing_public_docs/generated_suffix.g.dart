// Files with a known generator suffix (here `.g.dart`) are skipped even
// without a header, so nothing in this file should trigger
// `missing_public_docs`.

class GeneratedSuffixModel {
  String id = '';

  Map<String, Object?> toJson() => {'id': id};
}
