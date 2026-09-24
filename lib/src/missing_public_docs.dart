import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports public methods and fields that have no `///` documentation comment.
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

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addMethodDeclaration(this, visitor);
    registry.addFieldDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  final RuleContext context;

  _Visitor(this.rule, this.context);

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.documentationComment != null) return;
    if (_isPrivate(node.name.lexeme)) return;
    if (!_isInPublicDeclaration(node)) return;
    rule.reportAtToken(node.name);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (node.documentationComment != null) return;
    if (!_isInPublicDeclaration(node)) return;
    for (final variable in node.fields.variables) {
      if (_isPrivate(variable.name.lexeme)) continue;
      rule.reportAtToken(variable.name);
    }
  }

  bool _isPrivate(String name) => name.startsWith('_');

  /// Whether [node]'s enclosing class/mixin/extension/enum is itself public.
  ///
  /// Members of a private type are not part of the public API, so they are
  /// exempt.
  bool _isInPublicDeclaration(AstNode node) {
    // Members sit inside a body node (e.g. `BlockClassBody`), not directly
    // under the declaration.
    final parent = node.thisOrAncestorOfType<CompilationUnitMember>();
    return switch (parent) {
      ClassDeclaration() => !_isPrivate(parent.namePart.typeName.lexeme),
      EnumDeclaration() => !_isPrivate(parent.namePart.typeName.lexeme),
      ExtensionTypeDeclaration() =>
        !_isPrivate(parent.namePart.typeName.lexeme),
      MixinDeclaration() => !_isPrivate(parent.name.lexeme),
      ExtensionDeclaration(:final name?) => !_isPrivate(name.lexeme),
      _ => false,
    };
  }
}
