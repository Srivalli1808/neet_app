import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FactSlider extends StatefulWidget {
  const FactSlider({super.key});

  @override
  State<FactSlider> createState() => _FactSliderState();
}

class _FactSliderState extends State<FactSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _facts = [
    {
      'type': 'THOUGHT',
      'content': 'Success in NEET PG is not about memorizing everything. It is about mastering core high-yield concepts, identifying clinical patterns, and maintaining mental resilience.',
      'tag': '#Motivation',
    },
    {
      'type': 'CLINICAL FACT',
      'content': 'Pleomorphic Adenoma is the most common benign tumor of the salivary glands (usually parotid). Mucoepidermoid Carcinoma is the most common malignant salivary gland malignancy.',
      'tag': '#HighYieldPathology',
    },
    {
      'type': 'ANATOMY FACT',
      'content': 'The stapes bone in the middle ear is the smallest bone in the human body (approx 3mm). The femur in the thigh is the largest and strongest bone, bearing 30x body weight.',
      'tag': '#HighYieldAnatomy',
    },
    {
      'type': 'PHYSIOLOGY',
      'content': 'The cardiac output is about 5 L/min. During intense exercise, it can scale up to 25-30 L/min in trained athletes, primarily driven by heart rate and stroke volume.',
      'tag': '#HighYieldPhysiology',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF2E303F),
          width: 1.0,
        ),
      ),
      child: Column(
        children: [
          // Content slider
          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemCount: _facts.length,
              itemBuilder: (context, index) {
                final fact = _facts[index];
                Color badgeColor = AppTheme.copperOrange;
                if (fact['type'] == 'CLINICAL FACT') badgeColor = AppTheme.bronzeCopper;
                if (fact['type'] == 'ANATOMY FACT') badgeColor = AppTheme.silverGray;
                if (fact['type'] == 'PHYSIOLOGY') badgeColor = AppTheme.metallicGray;

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge and Tag
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: badgeColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: badgeColor.withOpacity(0.4), width: 0.8),
                            ),
                            child: Text(
                              fact['type']!,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: badgeColor,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Text(
                            fact['tag']!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.silverGray,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Content
                      Expanded(
                        child: Text(
                          fact['content']!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.black,
                            height: 1.35,
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Page indicators
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_facts.length, (index) {
                final isActive = _currentPage == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3.0),
                  height: 4.5,
                  width: isActive ? 14.0 : 4.5,
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.copperOrange : const Color(0xFF3B3D4F),
                    borderRadius: BorderRadius.circular(4.5),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
