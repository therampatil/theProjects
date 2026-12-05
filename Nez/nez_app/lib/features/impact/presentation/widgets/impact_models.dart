import 'dart:ui';
import '../../../feed/data/article_model.dart';
import '../../../feed/data/feed_provider.dart';

enum PanelType {
  overviewTemplate,
  analysisTemplate,
  contextTemplate,
  impactTemplate,
  paragraph,
  bullets,
}

class PanelData {
  PanelData({
    required this.label,
    required this.labelIndex,
    required this.content,
    required this.type,
    this.bullets,
    this.contextData,
    this.impactData,
    this.analysisData,
    this.article,
    this.isLoading = false,
    this.hasError = false,
    this.onRetry,
  });

  final String label;
  final String labelIndex;
  final String content;
  final PanelType type;
  final List<String>? bullets;

  final ContextData? contextData;
  final ImpactData? impactData;
  final AnalysisData? analysisData;
  final ApiArticle? article;

  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;

  PanelData copyWith({
    String? label,
    String? labelIndex,
    String? content,
    PanelType? type,
    List<String>? bullets,
    ContextData? contextData,
    ImpactData? impactData,
    AnalysisData? analysisData,
    ApiArticle? article,
    bool? isLoading,
    bool? hasError,
    VoidCallback? onRetry,
  }) {
    return PanelData(
      label: label ?? this.label,
      labelIndex: labelIndex ?? this.labelIndex,
      content: content ?? this.content,
      type: type ?? this.type,
      bullets: bullets ?? this.bullets,
      contextData: contextData ?? this.contextData,
      impactData: impactData ?? this.impactData,
      analysisData: analysisData ?? this.analysisData,
      article: article ?? this.article,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      onRetry: onRetry ?? this.onRetry,
    );
  }
}

List<PanelData> buildImpactPanels(
  ArticleImpact impact, {
  ApiArticle? article,
  bool isLoading = false,
  bool hasError = false,
  VoidCallback? onRetry,
}) {
  return [
    PanelData(
      label: 'OVERVIEW',
      labelIndex: '01',
      content: impact.whatHappened,
      type: PanelType.overviewTemplate,
      article: article,
      isLoading: false,
    ),
    PanelData(
      label: 'ANALYSIS',
      labelIndex: '02',
      content: '',
      type: PanelType.analysisTemplate,
      analysisData: impact.analysisData,
      article: article,
      isLoading: isLoading && impact.analysisData == null,
      hasError: hasError && impact.analysisData == null,
      onRetry: onRetry,
    ),
    PanelData(
      label: 'CONTEXT',
      labelIndex: '03',
      content: '',
      type: PanelType.contextTemplate,
      contextData: impact.contextData,
      article: article,
      isLoading: isLoading && impact.contextData == null,
      hasError: hasError && impact.contextData == null,
      onRetry: onRetry,
    ),
    PanelData(
      label: 'IMPACT',
      labelIndex: '04',
      content: '',
      type: PanelType.impactTemplate,
      impactData: impact.impactData,
      article: article,
      isLoading: isLoading && impact.impactData == null,
      hasError: hasError && impact.impactData == null,
      onRetry: onRetry,
    ),
  ];
}
