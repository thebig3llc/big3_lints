import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:big3_lints/src/rule_excludes.dart';

/// Reports public types, methods and fields that have no `///` documentation
/// comment.
class MissingPublicDocs extends AnalysisRule {
  /// The diagnostic reported by this rule.
  static const LintCode code = LintCode(
    'missing_public_docs',
    'Public members should have documentation comments.',
    correctionMessage: 'Add a documentation comment (///).',
  );

  /// Creates the rule.
  MissingPublicDocs()
    : super(
        name: 'missing_public_docs',
        description: 'Public members should have documentation comments (///)',
      );

  /// Files skipped through `analysis_options.yaml`. Kept on the rule so the
  /// parsed patterns are reused across libraries.
  late final RuleExcludes _excludes = RuleExcludes(name);

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context, _excludes);
    registry.addCompilationUnit(this, visitor);
    registry.addClassDeclaration(this, visitor);
    registry.addEnumDeclaration(this, visitor);
    registry.addExtensionDeclaration(this, visitor);
    registry.addExtensionTypeDeclaration(this, visitor);
    registry.addMixinDeclaration(this, visitor);
    registry.addMethodDeclaration(this, visitor);
    registry.addFieldDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  /// File suffixes written by common code generators (build_runner,
  /// freezed, auto_route, mockito, flutter_gen, protobuf).
  static const _generatedSuffixes = [
    '.g.dart',
    '.freezed.dart',
    '.gr.dart',
    '.mocks.dart',
    '.gen.dart',
    '.pb.dart',
    '.pbenum.dart',
    '.pbgrpc.dart',
    '.pbjson.dart',
    '.pbserver.dart',
  ];

  /// Matches the "do not edit" part of generated-file headers, such as
  /// `// GENERATED CODE - DO NOT MODIFY BY HAND` or
  /// `// Do not manually edit this file.`
  static final _doNotEdit = RegExp(
    r'do not (manually )?(modify|edit)',
    caseSensitive: false,
  );

  /// Widget methods that are exempt when overridden.
  static const _widgetOverrides = {'build', 'createState'};

  final AnalysisRule rule;

  final RuleContext context;

  final RuleExcludes excludes;

  /// Whether the compilation unit being visited is skipped: test code, a file
  /// excluded in `analysis_options.yaml`, or generated code.
  bool _skipUnit = false;

  _Visitor(this.rule, this.context, this.excludes);

  @override
  void visitCompilationUnit(CompilationUnit node) {
    _skipUnit =
        context.isInTestDirectory ||
        excludes.isExcluded(context) ||
        _isGenerated(node);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) =>
      _visitTypeDeclaration(node);

  @override
  void visitEnumDeclaration(EnumDeclaration node) =>
      _visitTypeDeclaration(node);

  @override
  void visitExtensionDeclaration(ExtensionDeclaration node) =>
      _visitTypeDeclaration(node);

  @override
  void visitExtensionTypeDeclaration(ExtensionTypeDeclaration node) =>
      _visitTypeDeclaration(node);

  @override
  void visitMixinDeclaration(MixinDeclaration node) =>
      _visitTypeDeclaration(node);

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (_skipUnit) return;
    if (node.documentationComment != null) return;
    if (_isPrivate(node.name.lexeme)) return;
    if (_isWidgetOverride(node)) return;
    if (!_isInPublicDeclaration(node)) return;
    rule.reportAtToken(node.name);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (_skipUnit) return;
    if (node.documentationComment != null) return;
    if (!_isInPublicDeclaration(node)) return;
    for (final variable in node.fields.variables) {
      if (_isPrivate(variable.name.lexeme)) continue;
      rule.reportAtToken(variable.name);
    }
  }

  bool _isPrivate(String name) => name.startsWith('_');

  /// Reports [node] if it is an undocumented public type declaration.
  void _visitTypeDeclaration(CompilationUnitMember node) {
    if (_skipUnit) return;
    if (node.documentationComment != null) return;
    final name = _typeName(node);
    if (name == null || _isPrivate(name.lexeme)) return;
    rule.reportAtToken(name);
  }

  /// Whether [node] is an `@override` of a widget lifecycle method
  /// (`build` or `createState`), which every widget implements and which
  /// has nothing to document.
  bool _isWidgetOverride(MethodDeclaration node) =>
      _widgetOverrides.contains(node.name.lexeme) &&
      node.metadata.any((annotation) => annotation.name.name == 'override');

  /// Whether [unit] is generated code, based on its file name or on a
  /// "generated ... do not edit" comment at the top of the file.
  bool _isGenerated(CompilationUnit unit) {
    final path = context.currentUnit?.file.path ?? '';
    if (_generatedSuffixes.any(path.endsWith)) return true;

    final header = StringBuffer();
    Token? comment = unit.beginToken.precedingComments;
    while (comment != null) {
      header.writeln(comment.lexeme);
      comment = comment.next;
    }
    final text = header.toString();
    return text.toLowerCase().contains('generated') &&
        _doNotEdit.hasMatch(text);
  }

  /// Whether [node]'s enclosing class/mixin/extension/enum is itself public.
  ///
  /// Members of a private type are not part of the public API, so they are
  /// exempt.
  bool _isInPublicDeclaration(AstNode node) {
    // Members sit inside a body node (e.g. `BlockClassBody`), not directly
    // under the declaration.
    final name = _typeName(node.thisOrAncestorOfType<CompilationUnitMember>());
    return name != null && !_isPrivate(name.lexeme);
  }

  /// The name of [declaration] if it is a class, enum, extension type, mixin
  /// or named extension; otherwise `null`.
  Token? _typeName(CompilationUnitMember? declaration) => switch (declaration) {
    ClassDeclaration() => declaration.namePart.typeName,
    EnumDeclaration() => declaration.namePart.typeName,
    ExtensionTypeDeclaration() => declaration.namePart.typeName,
    MixinDeclaration() => declaration.name,
    ExtensionDeclaration() => declaration.name,
    _ => null,
  };
}
