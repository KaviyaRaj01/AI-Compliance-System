import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'result_page.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final age = TextEditingController();
  final income = TextEditingController();
  final family = TextEditingController();
  final land = TextEditingController();
  final prevBenefits = TextEditingController();
  final lastAmount = TextEditingController();

  // Dropdown values
  String gender = "Female";
  String education = "Undergraduate";
  String institution = "Government";
  String category = "OBC";
  String region = "Rural";
  
  bool isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    age.dispose();
    income.dispose();
    family.dispose();
    land.dispose();
    prevBenefits.dispose();
    lastAmount.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => isLoading = true);

    try {
      var data = {
        "age": int.parse(age.text),
        "gender": gender,
        "annual_income": int.parse(income.text),
        "family_size": int.parse(family.text),
        "education_level": education,
        "institution_type": institution,
        "category": category,
        "region_type": region,
        "land_owned": double.parse(land.text),
        "previous_benefits": int.parse(prevBenefits.text),
        "benefit_amount_last_year": int.parse(lastAmount.text),
      };

      var result = await ApiService.predict(data);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultPage(result: result)),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.number,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          labelStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
          ),
        ),
        validator: validator ??
            (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter $label';
              }
              return null;
            },
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon, size: 20) : null,
          labelStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
        dropdownColor: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        items: items.map((e) {
          return DropdownMenuItem<String>(
            value: e,
            child: Text(
              e,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12, top: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        ...children,
        const SizedBox(height: 8),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // Material 3 Large AppBar
          SliverAppBar.large(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Eligibility Check',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
              titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
              expandedTitleScale: 1.5,
            ),
          ),
          
          // Form Content
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Info Card
                      Card(
                        color: colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: colorScheme.onPrimaryContainer,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Fill in the details below to check your eligibility for government schemes',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Personal Information Section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: _buildSection(
                            title: 'Personal Information',
                            children: [
                              _buildTextField(
                                label: 'Age',
                                controller: age,
                                hint: 'Enter your age',
                                icon: Icons.cake_outlined,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your age';
                                  }
                                  final age = int.tryParse(value);
                                  if (age == null || age < 1 || age > 120) {
                                    return 'Please enter a valid age';
                                  }
                                  return null;
                                },
                              ),
                              _buildDropdown(
                                label: 'Gender',
                                value: gender,
                                items: ["Female", "Male"],
                                onChanged: (v) => setState(() => gender = v!),
                                icon: Icons.person_outline,
                              ),
                              _buildDropdown(
                                label: 'Category',
                                value: category,
                                items: ["OBC", "SC", "ST", "General"],
                                onChanged: (v) => setState(() => category = v!),
                                icon: Icons.category_outlined,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Economic Information Section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: _buildSection(
                            title: 'Economic Details',
                            children: [
                              _buildTextField(
                                label: 'Annual Income',
                                controller: income,
                                hint: 'Enter annual income in ₹',
                                icon: Icons.account_balance_wallet_outlined,
                              ),
                              _buildTextField(
                                label: 'Family Size',
                                controller: family,
                                hint: 'Number of family members',
                                icon: Icons.family_restroom_outlined,
                              ),
                              _buildTextField(
                                label: 'Land Owned',
                                controller: land,
                                hint: 'Land owned in acres',
                                icon: Icons.landscape_outlined,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              ),
                              _buildDropdown(
                                label: 'Region',
                                value: region,
                                items: ["Rural", "Urban"],
                                onChanged: (v) => setState(() => region = v!),
                                icon: Icons.location_city_outlined,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Education Information Section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: _buildSection(
                            title: 'Education Details',
                            children: [
                              _buildDropdown(
                                label: 'Education Level',
                                value: education,
                                items: ["Undergraduate", "Postgraduate"],
                                onChanged: (v) => setState(() => education = v!),
                                icon: Icons.school_outlined,
                              ),
                              _buildDropdown(
                                label: 'Institution Type',
                                value: institution,
                                items: ["Government", "Aided", "Private"],
                                onChanged: (v) => setState(() => institution = v!),
                                icon: Icons.apartment_outlined,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Previous Benefits Section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: _buildSection(
                            title: 'Previous Benefits',
                            children: [
                              _buildTextField(
                                label: 'Previous Benefits Count',
                                controller: prevBenefits,
                                hint: 'Number of previous benefits received',
                                icon: Icons.history_outlined,
                              ),
                              _buildTextField(
                                label: 'Last Year Benefit Amount',
                                controller: lastAmount,
                                hint: 'Amount received last year in ₹',
                                icon: Icons.payments_outlined,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Submit Button
                      FilledButton.icon(
                        onPressed: isLoading ? null : submit,
                        icon: isLoading
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Text(isLoading ? 'Checking Eligibility...' : 'Check Eligibility'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}