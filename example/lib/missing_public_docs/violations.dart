// Every public type and member below should trigger `missing_public_docs`.

class UserService { // expect_lint: missing_public_docs
  String baseUrl = 'https://api.example.com'; // expect_lint: missing_public_docs

  int retries = 3, timeoutSeconds = 30; // expect_lint: missing_public_docs (x2)

  static const String version = '1.0.0'; // expect_lint: missing_public_docs

  void fetchUser(String id) {} // expect_lint: missing_public_docs

  Future<void> saveUser() async {} // expect_lint: missing_public_docs

  String get displayName => 'User'; // expect_lint: missing_public_docs

  set displayName(String value) {} // expect_lint: missing_public_docs

  static UserService create() => UserService(); // expect_lint: missing_public_docs
}

mixin Loggable { // expect_lint: missing_public_docs
  void log(String message) {} // expect_lint: missing_public_docs
}

extension StringX on String { // expect_lint: missing_public_docs
  String shout() => toUpperCase(); // expect_lint: missing_public_docs
}

enum Status { // expect_lint: missing_public_docs
  active,
  inactive;

  bool get isActive => this == Status.active; // expect_lint: missing_public_docs
}

// A regular (non-doc) comment does not count as documentation.
class Config { // expect_lint: missing_public_docs
  // Not a doc comment.
  bool debug = false; // expect_lint: missing_public_docs

  /* Also not a doc comment. */
  void reload() {} // expect_lint: missing_public_docs
}
