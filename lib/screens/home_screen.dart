import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../models/mascot_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kado_mascot.dart';
import 'study_session_screen.dart';
import 'feedback_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppStateProvider>().loadDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("KADO", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded, color: AppTheme.primaryBlue),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()));
            },
          )
        ],
      ),
      body: SafeArea(
        child: Consumer<AppStateProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              onRefresh: provider.loadDashboardData,
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  const Text(
                    "Hi, ready to learn?",
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Here is your daily snapshot.",
                    style: TextStyle(fontSize: 16, color: AppTheme.textDark.withValues(alpha: 0.6)),
                  ),
                  const SizedBox(height: 32),
                  
                  // Score Card
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          context,
                          "Current Focus",
                          "\${(provider.focusScore * 100).toInt()}%",
                          Icons.radar,
                          AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          context,
                          "Current Mood",
                          provider.mascotState.emoji,
                          Icons.mood,
                          AppTheme.primaryPurple,
                          isEmoji: true,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 48),

                  // Mascot
                  Center(
                    child: KadoMascot(
                      state: MascotState.happy,
                      size: 160,
                      showBubble: true,
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Start Session Button
                  ElevatedButton(
                    onPressed: () {
                      provider.startStudySession();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StudySessionScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    child: const Text("Start Study Session"),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color, {bool isEmoji = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: isEmoji ? 28 : 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
              fontFamily: isEmoji ? "Segoe UI Emoji" : null,
            ),
          ),
        ],
      ),
    );
  }
}
