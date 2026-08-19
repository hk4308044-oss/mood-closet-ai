import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

/// Feature #15 — Style Twin Matcher: Connect with community members sharing similar styles.
class StyleTwinScreen extends StatefulWidget {
  const StyleTwinScreen({super.key});

  @override
  State<StyleTwinScreen> createState() => _StyleTwinScreenState();
}

class _StyleTwinScreenState extends State<StyleTwinScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeCtrl;
  late Animation<double> _fade;

  bool _isSearching = false;
  bool _foundMatch = false;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _findMatch() async {
    setState(() => _isSearching = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _isSearching = false;
        _foundMatch = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Style Twin Matcher',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
      ),
      body: FadeTransition(
        opacity: _fade,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isSearching && !_foundMatch) ...[
                const Icon(Icons.people_alt_rounded, size: 80, color: AppColors.primaryPurple),
                const SizedBox(height: 24),
                const Text('Find Your Style Twin',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                const Text('We analyze your Fashion DNA and match you with community members who share your exact aesthetic. Trade tips, borrow ideas, and get inspired.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 14, height: 1.5)),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _findMatch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryPurple,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Search for Matches', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Colors.white)),
                  ),
                ),
              ],
              if (_isSearching) ...[
                const CircularProgressIndicator(color: AppColors.primaryPurple),
                const SizedBox(height: 20),
                const Text('Scanning community Fashion DNAs...', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ],
              if (_foundMatch) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: AppColors.primaryPurple.withValues(alpha: 0.2), blurRadius: 20)],
                    border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60, height: 60,
                            decoration: const BoxDecoration(color: AppColors.primaryPurpleBg, shape: BoxShape.circle),
                            child: const Center(child: Text('👩', style: TextStyle(fontSize: 30))),
                          ),
                          const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Icon(Icons.compare_arrows_rounded, color: AppColors.primaryPurple)),
                          Container(
                            width: 60, height: 60,
                            decoration: const BoxDecoration(color: AppColors.accentPinkLight, shape: BoxShape.circle),
                            child: const Center(child: Text('👱‍♀️', style: TextStyle(fontSize: 30))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Match Found!', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.primaryPurple)),
                      const SizedBox(height: 8),
                      const Text('You and Sarah K. both have "Minimalist Elegant" Fashion DNA with a shared love for neutral tones and blazers.',
                          textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message request sent!')));
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.matchGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Say Hello 👋', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
