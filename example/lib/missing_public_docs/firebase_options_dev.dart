// Per-flavor options file with its tool header removed, so the rule can't
// tell it was generated. It is skipped only because
// `example/analysis_options.yaml` excludes `**/firebase_options*.dart` under
// `big3_lints: missing_public_docs: exclude:`, so nothing in this file should
// trigger `missing_public_docs`.

class DevFirebaseOptions {
  static const String projectId = 'fake-dev-project';
}
