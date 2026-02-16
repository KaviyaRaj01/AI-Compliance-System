import 'package:flutter/material.dart';
import 'dart:math' as math;

class ResultPage extends StatefulWidget {
  final Map result;
  
  const ResultPage({super.key, required this.result});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOutBack,
    ));

    _slideController.forward();
    _scaleController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Color _getDecisionColor(String decision, ColorScheme colorScheme) {
    final lower = decision.toLowerCase();
    if (lower.contains('approved')) return colorScheme.tertiary;
    if (lower.contains('manual')) return Colors.orange;
    return colorScheme.error;
  }

  IconData _getDecisionIcon(String decision) {
    final lower = decision.toLowerCase();
    if (lower.contains('approved')) return Icons.check_circle;
    if (lower.contains('manual')) return Icons.schedule;
    return Icons.cancel;
  }

  Color _getRiskColor(String riskLevel, ColorScheme colorScheme) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return colorScheme.tertiary;
      case 'medium':
        return Colors.orange;
      case 'high':
        return colorScheme.error;
      default:
        return colorScheme.onSurfaceVariant;
    }
  }

  Widget _buildDecisionSummaryCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    
    final finalDecision = widget.result["final_decision"]?.toString() ?? "Unknown";
    final decisionSummary = widget.result["decision_summary"] as Map<String, dynamic>? ?? {};
    
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _getDecisionColor(finalDecision, colorScheme),
              _getDecisionColor(finalDecision, colorScheme).withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getDecisionIcon(finalDecision),
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        decisionSummary['message'] ?? finalDecision,
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        decisionSummary['description'] ?? '',
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDecisionMetric(
                    'Eligibility',
                    widget.result['eligibility']?['eligible'] ?? 'N/A',
                    Icons.check_box,
                    Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildDecisionMetric(
                    'Rule Check',
                    widget.result['rule_compliance']?['rule_check'] ?? 'N/A',
                    Icons.rule,
                    Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecisionMetric(
    String label,
    String value,
    IconData icon,
    Color textColor,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: textColor),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: textColor.withOpacity(0.7),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: colorScheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildFactorItem({
    required String text,
    required bool isPositive,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = isPositive ? colorScheme.tertiary : colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            child: Icon(
              isPositive ? Icons.add_circle : Icons.remove_circle,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuleItem({
    required String text,
    required bool passed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = passed ? colorScheme.tertiary : colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: Icon(
              passed ? Icons.check_circle : Icons.cancel,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(
                color: passed
                    ? colorScheme.onSurface
                    : colorScheme.error.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Extract data from result with proper null checking
    final eligibility = widget.result["eligibility"] as Map<String, dynamic>? ?? {};
    final riskAssessment = widget.result["risk_assessment"] as Map<String, dynamic>? ?? {};
    final ruleCompliance = widget.result["rule_compliance"] as Map<String, dynamic>? ?? {};
    final contributingFactors = widget.result["contributing_factors"] as Map<String, dynamic>? ?? {};

    final positiveFactors = contributingFactors["positive_factors"] as List<dynamic>? ?? [];
    final negativeFactors = contributingFactors["negative_factors"] as List<dynamic>? ?? [];
    final passedRules = ruleCompliance["passed_rules"] as List<dynamic>? ?? [];
    final failedRules = ruleCompliance["failed_rules"] as List<dynamic>? ?? [];

    final riskLevel = riskAssessment["risk_level"]?.toString() ?? "Unknown";
    final riskScore = riskAssessment["risk_score"] is String
        ? double.tryParse(riskAssessment["risk_score"] as String) ?? 0.0
        : (riskAssessment["risk_score"] as num?)?.toDouble() ?? 0.0;

    final eligibilityProb = eligibility["eligibility_probability"] is String
        ? double.tryParse(eligibility["eligibility_probability"] as String) ?? 0.0
        : (eligibility["eligibility_probability"] as num?)?.toDouble() ?? 0.0;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // Material 3 AppBar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Eligibility Assessment Results',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: SlideTransition(
              position: _slideAnimation,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ==================== DECISION SUMMARY CARD ====================
                    _buildDecisionSummaryCard(),
                    const SizedBox(height: 24),

                    // ==================== KEY METRICS ROW ====================
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            elevation: 0,
                            color: colorScheme.surfaceContainerHighest,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Eligibility',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    eligibilityProb.toStringAsFixed(2),
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  Text(
                                    'Probability',
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            elevation: 0,
                            color: colorScheme.surfaceContainerHighest,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Risk Level',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    riskLevel.toUpperCase(),
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: _getRiskColor(riskLevel, colorScheme),
                                    ),
                                  ),
                                  Text(
                                    riskScore.toStringAsFixed(2),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ==================== RISK ASSESSMENT SECTION ====================
                    _buildSectionCard(
                      title: 'Risk Assessment',
                      icon: Icons.security,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _getRiskColor(riskLevel, colorScheme).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                riskAssessment["risk_explanation"]?.toString() ?? "Risk assessment completed",
                                style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                riskAssessment["risk_detail"]?.toString() ?? "",
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ==================== CONTRIBUTING FACTORS SECTION ====================
                    if (positiveFactors.isNotEmpty || negativeFactors.isNotEmpty)
                      _buildSectionCard(
                        title: 'Contributing Factors',
                        icon: Icons.insights,
                        children: [
                          if (positiveFactors.isNotEmpty) ...[
                            Text(
                              '✅ Positive Factors',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.tertiary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...positiveFactors.map((factor) {
                              return _buildFactorItem(
                                text: factor.toString(),
                                isPositive: true,
                              );
                            }).toList(),
                            if (negativeFactors.isNotEmpty) const SizedBox(height: 16),
                          ],
                          if (negativeFactors.isNotEmpty) ...[
                            Text(
                              '❌ Negative Factors',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...negativeFactors.map((factor) {
                              return _buildFactorItem(
                                text: factor.toString(),
                                isPositive: false,
                              );
                            }).toList(),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),

                    // ==================== RULE COMPLIANCE SECTION ====================
                    if (passedRules.isNotEmpty || failedRules.isNotEmpty)
                      _buildSectionCard(
                        title: 'Rule Compliance',
                        icon: Icons.rule,
                        children: [
                          if (passedRules.isNotEmpty) ...[
                            Text(
                              'Passed Rules',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.tertiary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...passedRules.map((rule) {
                              return _buildRuleItem(
                                text: rule.toString(),
                                passed: true,
                              );
                            }).toList(),
                            if (failedRules.isNotEmpty) const SizedBox(height: 16),
                          ],
                          if (failedRules.isNotEmpty) ...[
                            Text(
                              'Failed Rules',
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.error,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...failedRules.map((rule) {
                              return _buildRuleItem(
                                text: rule.toString(),
                                passed: false,
                              );
                            }).toList(),
                          ],
                        ],
                      ),
                    const SizedBox(height: 24),

                    // ==================== INFO CARD ====================
                    Card(
                      color: colorScheme.tertiaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: colorScheme.onTertiaryContainer,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'This assessment is based on comprehensive analysis of your application through rule-based evaluation and machine learning models for fraud detection and eligibility prediction.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onTertiaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ==================== ACTION BUTTONS ====================
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Check Again'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Share functionality coming soon'),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.share),
                            label: const Text('Share'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}