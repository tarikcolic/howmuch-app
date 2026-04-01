import 'package:flutter/material.dart';

class TimelineScreen extends StatefulWidget {
  final Function(double, int) onGoalSet; 
  final VoidCallback onCancelGoal; // Added callback to cancel the goal
  final double currentGoal;             
  final int currentDays;
  final String currencySymbol; 

  const TimelineScreen({
    super.key, 
    required this.onGoalSet, 
    required this.onCancelGoal,
    required this.currentGoal, 
    required this.currentDays,
    required this.currencySymbol,
  });

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  late TextEditingController _moneyController;
  late TextEditingController _daysController;

  @override
  void initState() {
    super.initState();
    _moneyController = TextEditingController(text: widget.currentGoal > 0 ? widget.currentGoal.toStringAsFixed(2) : '');
    _daysController = TextEditingController(text: widget.currentDays > 0 ? widget.currentDays.toString() : '');
  }

  @override
  Widget build(BuildContext context) {
    double dailyAmount = (widget.currentDays > 0) ? widget.currentGoal / widget.currentDays : 0.0;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Planning & Goals', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          TextField(
            controller: _moneyController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Target Amount (${widget.currencySymbol})', border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _daysController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Number of Days', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () {
              double? money = double.tryParse(_moneyController.text);
              int? days = int.tryParse(_daysController.text);
              if (money != null && days != null && days > 0) {
                widget.onGoalSet(money, days); 
                FocusScope.of(context).unfocus();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary, 
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              minimumSize: const Size.fromHeight(45)
            ),
            child: const Text('Save & Reset Current Progress'),
          ),
          const Divider(height: 40),
          
          if (widget.currentDays > 0) ...[
            Text('Daily Target: ${widget.currencySymbol}${dailyAmount.toStringAsFixed(2)}', 
              style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary, fontSize: 16)),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.currentDays,
                itemBuilder: (context, index) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text('${index + 1}')),
                    title: Text('DAY ${index + 1}'),
                    trailing: Text('${widget.currencySymbol}${dailyAmount.toStringAsFixed(2)}', 
                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // "Cancel this goal" button at the bottom
            TextButton.icon(
              onPressed: () {
                widget.onCancelGoal();
                setState(() {
                  _moneyController.clear();
                  _daysController.clear();
                });
              }, 
              icon: const Icon(Icons.cancel, color: Colors.red), 
              label: const Text("Cancel this goal", style: TextStyle(color: Colors.red)),
            )
          ],
        ],
      ),
    );
  }
}