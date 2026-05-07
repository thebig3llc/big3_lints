import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

class MissingPublicDocs extends AnalysisRule {
  static const LintCode code = LintCode(
    'missing_public_docs',
    'Public members should have documentation comments.',
    correctionMessage: 'Add a documentation comment (///).',
    severity: DiagnosticSeverity.WARNING,
  );

  MissingPublicDocs()
    : super(
        name: 'missing_public_docs',
        description: 'Public members should have documentation comments (///)',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addCompilationUnit(
      this,
      MissingPublicDocsVisitor(
        reportNode: reportAtNode,
        reportToken: reportAtToken,
      ),
    );
  }
}

class MissingPublicDocsVisitor extends RecursiveAstVisitor<void> {
  final void Function(AstNode) reportNode;
  final void Function(Token) reportToken;

  MissingPublicDocsVisitor({
    required this.reportNode,
    required this.reportToken,
  });

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (!node.name.lexeme.startsWith('_') &&
        node.documentationComment == null) {
      reportNode(node);
    }
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    if (node.documentationComment != null) {
      super.visitFieldDeclaration(node);
      return;
    }
    for (final v in node.fields.variables) {
      if (!v.name.lexeme.startsWith('_')) {
        reportToken(v.name);
      }
    }
    super.visitFieldDeclaration(node);
  }
}
