import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'form_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, dynamic>> scholarship;
  
  @override
  void initState() {
    super.initState();
    scholarship = ApiService.getScholarshipDetails();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: FutureBuilder<Map<String, dynamic>>(
        future: scholarship,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                color: colorScheme.primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Unable to load scholarship details',
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        scholarship = ApiService.getScholarshipDetails();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No data'));
          }

          final data = snapshot.data!;
          return CustomScrollView(
            slivers: [
              // ==================== HERO SECTION ====================
              SliverAppBar.large(
                expandedHeight: 280,
                floating: false,
                pinned: false,
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          colorScheme.primary,
                          colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'National Merit Scholarship',
                            style: textTheme.displaySmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            data['short_description'] ?? '',
                            style: textTheme.bodyLarge?.copyWith(
                              color: colorScheme.onPrimary.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: FilledButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const FormPage(),
                                  ),
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: colorScheme.onPrimary,
                                foregroundColor: colorScheme.primary,
                              ),
                              child: Text(
                                'Check Eligibility',
                                style: textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  titlePadding: EdgeInsets.zero,
                  collapseMode: CollapseMode.parallax,
                ),
              ),
              
              // ==================== CONTENT SLIVER ====================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ===== ABOUT SECTION =====
                      _buildSection(
                        context,
                        title: '📘 About the Scholarship',
                        children: [
                          _buildInfoCard(
                            context,
                            title: 'Vision',
                            content: data['vision_statement'] ?? '',
                          ),
                          const SizedBox(height: 12),
                          _buildInfoCard(
                            context,
                            title: 'Target Students',
                            content: data['target_students'] ?? '',
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ===== ELIGIBILITY CRITERIA SECTION =====
                      _buildSection(
                        context,
                        title: '✅ Eligibility Criteria',
                        children: [
                          _buildEligibilityItem(
                            context,
                            icon: Icons.money,
                            title: 'Annual Income',
                            detail: data['eligibility_criteria']['income_limit']
                                ['description'] ?? '',
                            highlight:
                                '₹${data['eligibility_criteria']['income_limit']['value'] ?? 0}',
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.cake,
                            title: 'Age Range',
                            detail: data['eligibility_criteria']['age_range']
                                ['description'] ?? '',
                            highlight:
                                '${data['eligibility_criteria']['age_range']['min']}-${data['eligibility_criteria']['age_range']['max']} years',
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.school,
                            title: 'Institution Type',
                            detail: data['eligibility_criteria']
                                    ['institution_types']
                                .join(', '),
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.landscape,
                            title: 'Land Ownership',
                            detail: data['eligibility_criteria']
                                    ['land_ownership_limit']['description'] ??
                                '',
                            highlight:
                                'Max ${data['eligibility_criteria']['land_ownership_limit']['value']} acres',
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.history,
                            title: 'Previous Scholarships',
                            detail: data['eligibility_criteria']
                                    ['max_previous_benefits']['description'] ??
                                '',
                            highlight:
                                'Max ${data['eligibility_criteria']['max_previous_benefits']['value']}',
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.group,
                            title: 'Category',
                            detail: data['eligibility_criteria']
                                    ['eligible_categories']
                                .join(', '),
                          ),
                          _buildEligibilityItem(
                            context,
                            icon: Icons.location_on,
                            title: 'Eligible Regions',
                            detail: data['eligibility_criteria']
                                    ['eligible_regions']
                                .join(', '),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ===== BENEFITS SECTION =====
                      _buildSection(
                        context,
                        title: '💰 Scholarship Benefits',
                        children: [
                          Card(
                            color: colorScheme.primaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.attach_money,
                                        size: 32,
                                        color: colorScheme.primary,
                                      ),
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Annual Amount',
                                            style: textTheme.labelLarge,
                                          ),
                                          Text(
                                            '₹${data['annual_benefit_amount'] ?? 0} per year',
                                            style: textTheme.headlineSmall
                                                ?.copyWith(
                                              color: colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const Divider(height: 24),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.account_balance,
                                        size: 28,
                                        color: colorScheme.secondary,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Payment Method',
                                              style: textTheme.labelMedium,
                                            ),
                                            Text(
                                              data['payment_method'] ?? '',
                                              style:
                                                  textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Fund Coverage',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          ..._buildCoverageList(
                            context,
                            data['fund_coverage'] ?? [],
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ===== REQUIRED DOCUMENTS SECTION =====
                      _buildSection(
                        context,
                        title: '📄 Required Documents',
                        children: [
                          _buildDocumentItem(
                            context,
                            icon: Icons.badge,
                            title: 'Identity Proof',
                            detail: 'Aadhar Card, Pan Card, or Passport',
                          ),
                          _buildDocumentItem(
                            context,
                            icon: Icons.description,
                            title: 'Income Certificate',
                            detail: 'From Taluk/Revenue Office',
                          ),
                          _buildDocumentItem(
                            context,
                            icon: Icons.school,
                            title: 'Educational Documents',
                            detail: '10th/12th certificates and admission letter',
                          ),
                          _buildDocumentItem(
                            context,
                            icon: Icons.home,
                            title: 'Property Documents',
                            detail: 'Land/property documents if applicable',
                          ),
                          _buildDocumentItem(
                            context,
                            icon: Icons.account_balance_wallet,
                            title: 'Bank Details',
                            detail: 'Bank account and IFSC code for transfer',
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ===== CTA BUTTON =====
                      Card(
                        color: colorScheme.primary.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Ready to Apply?',
                                style: textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Check your eligibility for this scholarship through our comprehensive assessment.',
                                style: textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const FormPage(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.arrow_forward),
                                label: const Text('Check Eligibility'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.headlineMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEligibilityItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String detail,
    String? highlight,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: textTheme.bodySmall,
                    ),
                    if (highlight != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          highlight,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCoverageList(
    BuildContext context,
    List<dynamic> items,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return items.map((item) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: colorScheme.tertiary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.toString(),
                style: textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildDocumentItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String detail,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: colorScheme.tertiary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
