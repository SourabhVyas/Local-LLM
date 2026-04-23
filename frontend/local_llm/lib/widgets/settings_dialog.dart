import 'package:flutter/material.dart';

/// Dialog for editing application settings
class SettingsDialog extends StatefulWidget {
  final double initialTemperature;
  final String initialSystemPrompt;
  final Function(double temperature, String systemPrompt) onApply;

  const SettingsDialog({
    Key? key,
    required this.initialTemperature,
    required this.initialSystemPrompt,
    required this.onApply,
  }) : super(key: key);

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late double _tempValue;
  late TextEditingController _promptController;

  @override
  void initState() {
    super.initState();
    _tempValue = widget.initialTemperature;
    _promptController = TextEditingController(text: widget.initialSystemPrompt);
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E),
      title: const Text('Settings', style: TextStyle(color: Colors.white)),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Temperature',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _tempValue,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    activeColor: Colors.tealAccent,
                    inactiveColor: Colors.white12,
                    onChanged: (v) => setState(() => _tempValue = v),
                  ),
                ),
                Text(
                  _tempValue.toStringAsFixed(1),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'System prompt',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _promptController,
              maxLines: 5,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF2A2A2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: Colors.white38),
          ),
        ),
        TextButton(
          onPressed: () {
            widget.onApply(_tempValue, _promptController.text);
            Navigator.pop(context);
          },
          child: const Text(
            'Apply',
            style: TextStyle(color: Colors.tealAccent),
          ),
        ),
      ],
    );
  }
}
