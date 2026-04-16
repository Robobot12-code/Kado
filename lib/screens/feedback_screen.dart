import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state_provider.dart';
import '../models/mascot_state.dart';
import '../theme/app_theme.dart';
import '../widgets/kado_mascot.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your Insights", style: TextStyle(color: AppTheme.textDark)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textDark),
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Encouragement from Kado
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const KadoMascot(
                      state: MascotState.encouraging,
                      size: 80,
                      showBubble: false,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Great Job!",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "You're making excellent progress. I'm proud of you!",
                            style: TextStyle(
                              color: AppTheme.textDark.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              
              Text(
                "Focus History",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              
              _buildFocusChart(provider.focusHistory),

              const SizedBox(height: 32),
              
              Text(
                "Messages Sent",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              
              if (provider.messageHistory.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    "No messages sent yet. Remember, I'm here if you need help!",
                    style: TextStyle(color: AppTheme.textDark.withValues(alpha: 0.5)),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...provider.messageHistory.reversed.map((msg) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.2),
                        child: Icon(
                          msg.isAnonymous ? Icons.visibility_off : Icons.chat_bubble,
                          color: AppTheme.primaryPurple,
                          size: 20,
                        ),
                      ),
                      title: Text(msg.text, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        DateFormat('MMM d, h:mm a').format(msg.timestamp),
                      ),
                      trailing: msg.isAnonymous 
                          ? const Text("Anonymous", style: TextStyle(fontSize: 12, color: Colors.grey)) 
                          : null,
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFocusChart(List<double> data) {
    if (data.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(child: Text("No focus data yet. Start a session!")),
      );
    }

    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: data.take(15).map((score) {
          return Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 20,
              height: score * 100,
              decoration: BoxDecoration(
                color: score > 0.75 ? AppTheme.primaryGreen : (score > 0.45 ? AppTheme.primaryBlue : Colors.orangeAccent),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
