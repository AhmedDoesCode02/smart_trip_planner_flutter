import 'package:equatable/equatable.dart';

/// Value object representing token usage metrics for AI API calls
class TokenUsage extends Equatable {
  const TokenUsage({
    required this.promptTokens,
    required this.completionTokens,
    required this.totalTokens,
    this.estimatedCost,
  });

  final int promptTokens;
  final int completionTokens;
  final int totalTokens;
  final double? estimatedCost; // Cost in USD

  /// Creates TokenUsage from JSON map
  factory TokenUsage.fromJson(Map<String, dynamic> json) {
    return TokenUsage(
      promptTokens: json['promptTokens'] as int,
      completionTokens: json['completionTokens'] as int,
      totalTokens: json['totalTokens'] as int,
      estimatedCost: json['estimatedCost'] as double?,
    );
  }

  /// Converts TokenUsage to JSON map
  Map<String, dynamic> toJson() {
    return {
      'promptTokens': promptTokens,
      'completionTokens': completionTokens,
      'totalTokens': totalTokens,
      if (estimatedCost != null) 'estimatedCost': estimatedCost,
    };
  }

  /// Creates a copy of this TokenUsage with updated fields
  TokenUsage copyWith({
    int? promptTokens,
    int? completionTokens,
    int? totalTokens,
    double? estimatedCost,
  }) {
    return TokenUsage(
      promptTokens: promptTokens ?? this.promptTokens,
      completionTokens: completionTokens ?? this.completionTokens,
      totalTokens: totalTokens ?? this.totalTokens,
      estimatedCost: estimatedCost ?? this.estimatedCost,
    );
  }

  /// Creates an empty TokenUsage instance
  factory TokenUsage.empty() {
    return const TokenUsage(
      promptTokens: 0,
      completionTokens: 0,
      totalTokens: 0,
    );
  }

  /// Adds another TokenUsage to this one
  TokenUsage operator +(TokenUsage other) {
    return TokenUsage(
      promptTokens: promptTokens + other.promptTokens,
      completionTokens: completionTokens + other.completionTokens,
      totalTokens: totalTokens + other.totalTokens,
      estimatedCost: estimatedCost != null && other.estimatedCost != null
          ? estimatedCost! + other.estimatedCost!
          : null,
    );
  }

  /// Calculates estimated cost based on OpenAI GPT-4 pricing
  /// Input: $0.03 per 1K tokens, Output: $0.06 per 1K tokens
  double calculateOpenAICost() {
    const inputCostPer1K = 0.03;
    const outputCostPer1K = 0.06;
    
    final inputCost = (promptTokens / 1000) * inputCostPer1K;
    final outputCost = (completionTokens / 1000) * outputCostPer1K;
    
    return inputCost + outputCost;
  }

  /// Formatted cost string for display
  String get formattedCost {
    final cost = estimatedCost ?? calculateOpenAICost();
    if (cost < 0.01) {
      return '<\$0.01';
    }
    return '\$${cost.toStringAsFixed(2)}';
  }

  /// Summary string for display
  String get summary {
    return '$totalTokens tokens (${formattedCost})';
  }

  /// Whether this represents zero usage
  bool get isEmpty => totalTokens == 0;

  /// Whether this represents non-zero usage
  bool get isNotEmpty => totalTokens > 0;

  @override
  List<Object?> get props => [
        promptTokens,
        completionTokens,
        totalTokens,
        estimatedCost,
      ];
}