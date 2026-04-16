import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';

class SilentCommunicationButton extends StatelessWidget {
  const SilentCommunicationButton({super.key});

  void _showHelpOptions(BuildContext context) {
    bool isAnonymous = false;
    final List<String> helpOptions = [
      "I didn't understand",
      "Please repeat",
      "I need help",
      "I need a break",
      "Restroom request"
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Need Help?",
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text("Send Anonymously"),
                    value: isAnonymous,
                    onChanged: (val) {
                      setState(() {
                        isAnonymous = val;
                      });
                    },
                    activeTrackColor: AppTheme.primaryBlue.withValues(alpha: 0.5),
                    activeThumbColor: AppTheme.primaryBlue,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  ...helpOptions.map((option) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<AppStateProvider>().sendHelpMessage(option, isAnonymous);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Message sent to teacher"),
                            backgroundColor: AppTheme.primaryGreen,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple.withValues(alpha: 0.2),
                        foregroundColor: AppTheme.textDark,
                      ),
                      child: Text(option),
                    ),
                  )),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showHelpOptions(context),
      backgroundColor: AppTheme.primaryBlue,
      icon: const Icon(Icons.help_outline, color: Colors.white),
      label: const Text(
        "Need Help?",
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
