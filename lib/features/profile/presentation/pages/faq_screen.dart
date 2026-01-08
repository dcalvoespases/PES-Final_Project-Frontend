import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peskaos_front/l10n/app_localizations.dart';

class FAQScreen extends StatefulWidget {
  const FAQScreen({super.key});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> with SingleTickerProviderStateMixin {
  late final List<bool> _isExpanded;

  List<_FAQItem> get _faqItems => [
      // CUENTA
      _FAQItem(
        question: AppLocalizations.of(context)!.faqRegisterQ,
        answer: AppLocalizations.of(context)!.faqRegisterA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqLoginQ,
        answer: AppLocalizations.of(context)!.faqLoginA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqLogoutQ,
        answer: AppLocalizations.of(context)!.faqLogoutA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqForgotPasswordQ,
        answer: AppLocalizations.of(context)!.faqForgotPasswordA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqEditProfileQ,
        answer: AppLocalizations.of(context)!.faqEditProfileA,
      ),

      // ECOPOINTS
      _FAQItem(
        question: AppLocalizations.of(context)!.faqEcopointsQ,
        answer: AppLocalizations.of(context)!.faqEcopointsA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqHowToEarnEcoPointsQ,
        answer: AppLocalizations.of(context)!.faqHowToEarnEcoPointsA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqEcoPointsLimitQ,
        answer: AppLocalizations.of(context)!.faqEcoPointsLimitA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqRedeemPointsQ,
        answer: AppLocalizations.of(context)!.faqRedeemPointsA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqTransferPointsQ,
        answer: AppLocalizations.of(context)!.faqTransferPointsA,
      ),

      // USO DE LA APP / RECICLAJE
      _FAQItem(
        question: AppLocalizations.of(context)!.faqWhereToThrowQ,
        answer: AppLocalizations.of(context)!.faqWhereToThrowA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqRouteToRecyclingPointQ,
        answer: AppLocalizations.of(context)!.faqRouteToRecyclingPointA,
      ),

      // USUARIOS
      _FAQItem(
        question: AppLocalizations.of(context)!.faqBlockUserQ,
        answer: AppLocalizations.of(context)!.faqBlockUserA,
      ),
      _FAQItem(
        question: AppLocalizations.of(context)!.faqReportUserQ,
        answer: AppLocalizations.of(context)!.faqReportUserA,
      ),
    ];


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isExpanded = List.filled(_faqItems.length, false);
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundColor = Color(0xFFF5F5F5);
    const Color darkGreen = Color(0xFF4E8138);
    const Color logoColor = Color(0xFF4E8138);
    const Color cardColor = Colors.white;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4E8138), Color(0xFF4E8138)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.faqHeader,
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _faqItems.length,
                itemBuilder: (context, index) {
                  final item = _faqItems[index];
                  final expanded = _isExpanded[index];
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      gradient: expanded
                          ? const LinearGradient(
                              colors: [Color(0xFFE6F0E6), Color(0xFFF5F5F5)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: cardColor,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(expanded ? 0.15 : 0.05),
                          blurRadius: expanded ? 10 : 6,
                          offset: Offset(0, expanded ? 6 : 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          setState(() {
                            _isExpanded[index] = !_isExpanded[index];
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.question,
                                      style: GoogleFonts.montserrat(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: darkGreen,
                                      ),
                                    ),
                                  ),
                                  AnimatedRotation(
                                    turns: expanded ? 0.5 : 0.0,
                                    duration: const Duration(milliseconds: 300),
                                    child: Icon(
                                      Icons.keyboard_arrow_down,
                                      color: darkGreen,
                                      size: 24,
                                    ),
                                  ),
                                ],
                              ),
                              AnimatedCrossFade(
                                firstChild: const SizedBox.shrink(),
                                secondChild: Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    item.answer,
                                    style: GoogleFonts.montserrat(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black87,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                crossFadeState: expanded
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                                duration: const Duration(milliseconds: 300),
                                firstCurve: Curves.easeInOut,
                                secondCurve: Curves.easeInOut,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FAQItem {
  final String question;
  final String answer;

  _FAQItem({required this.question, required this.answer});
}
