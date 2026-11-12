import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/l10n.dart';
import 'language_page.dart';

class TermsPage extends StatefulWidget {
  static const String routeName = '/terms';

  const TermsPage({super.key});

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  bool _agreed = false;
  final ScrollController _scrollController = ScrollController();

  Future<void> _acceptTerms() async {
    if (!_agreed) return;

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('terms_accepted', true);

    if (context.mounted) {
      Navigator.pushReplacementNamed(context, LanguagePage.routeName);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      color: scheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          L10n.of().termsAndConditions,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          L10n.of().pleaseReadAndAccept,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Introduction
                    _buildSection(
                      title: L10n.of().welcomeToMinddcare,
                      content: L10n.of().termsIntro,
                    ),
                    const SizedBox(height: 24),
                    // Data Privacy
                    _buildSection(
                      title: L10n.of().dataPrivacySecurity,
                      content: L10n.of().termsPrivacy,
                    ),
                    const SizedBox(height: 24),
                    // Medical Disclaimer
                    _buildSection(
                      title: L10n.of().medicalDisclaimer,
                      content: L10n.of().termsDisclaimer,
                    ),
                    const SizedBox(height: 24),
                    // User Responsibilities
                    _buildSection(
                      title: L10n.of().userResponsibilities,
                      content: L10n.of().termsResponsibilities,
                    ),
                    const SizedBox(height: 24),
                    // Limitations
                    _buildSection(
                      title: L10n.of().limitationsOfService,
                      content: L10n.of().termsLimitations,
                    ),
                    const SizedBox(height: 24),
                    // Intellectual Property
                    _buildSection(
                      title: L10n.of().intellectualProperty,
                      content: L10n.of().termsIp,
                    ),
                    const SizedBox(height: 24),
                    // Acceptance
                    _buildSection(
                      title: L10n.of().acceptanceOfTerms,
                      content: L10n.of().termsAcceptance,
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            // Footer with Agreement Checkbox and Button
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Agreement Checkbox
                  InkWell(
                    onTap: () {
                      setState(() {
                        _agreed = !_agreed;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _agreed ? scheme.primary : Colors.grey.shade400,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            color: _agreed ? scheme.primary : Colors.transparent,
                          ),
                          child: _agreed
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            L10n.of().iHaveReadAndAgree,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Accept Button
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _agreed ? _acceptTerms : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        L10n.of().iAgree,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.zero, // Edge to edge - no border radius
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
