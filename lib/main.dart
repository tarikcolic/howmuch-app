import 'package:flutter/material.dart';
import 'timeline.dart';
import 'settings.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'HowMuch'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  double balance = 1000.00;
  double savings = 0.00;
  double totalSavings = 0.00;
  double goalAmount = 0.00;
  int goalDays = 0; 
  
  List<double> _history = [];

  int _selectedIndex = 1;
  final TextEditingController _transferController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();

  void _setNewGoal(double money, int days) {
    setState(() {
      goalAmount = money;
      goalDays = days;
      savings = 0.00;
      _history = [];       
    });
  }

  void _updateBalance() {
    double? newBal = double.tryParse(_balanceController.text);
    if (newBal != null) {
      setState(() => balance = newBal);
      _balanceController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _transferToSavings() {
    if (goalAmount <= 0) return;

    double? amount = double.tryParse(_transferController.text);
    double remainingNeeded = goalAmount - savings;

    if (amount != null && amount > 0 && amount <= balance) {
      double actualTransfer = (amount > remainingNeeded) ? remainingNeeded : amount;
      
      setState(() {
        balance -= actualTransfer;
        savings += actualTransfer;
        totalSavings += actualTransfer;
        _history.insert(0, actualTransfer); 
      });
      _transferController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Widget _buildHomeContent() {
    double progress = (goalAmount > 0) ? (savings / goalAmount).clamp(0.0, 1.0) : 0.0;
    double remainingNeeded = goalAmount - savings;
    bool isGoalReached = goalAmount > 0 && savings >= goalAmount;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  SizedBox(
                    height: 80, width: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          backgroundColor: Colors.grey.shade200,
                          color: isGoalReached ? Colors.green : Colors.deepPurple,
                        ),
                        Center(child: Text('${(progress * 100).toInt()}%')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(isGoalReached ? 'Goal Achieved! 🎉' : 'Current Goal', 
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('\$${savings.toStringAsFixed(2)} of \$${goalAmount.toStringAsFixed(2)}', 
                          style: TextStyle(fontSize: 18, color: isGoalReached ? Colors.green : Colors.deepPurple)),
                        if (goalDays > 0) Text('Timeframe: $goalDays Days', style: const TextStyle(fontSize: 12)),
                        
                        if (!isGoalReached && goalAmount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text('Add \$${remainingNeeded.toStringAsFixed(2)} more to finish', 
                              style: const TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          Text('Balance: \$${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text('So far you\'ve saved: \$${totalSavings.toStringAsFixed(2)}', 
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.amber)),
          
          const SizedBox(height: 15),

          TextField(
            controller: _balanceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Edit Balance', prefixIcon: Icon(Icons.edit)),
          ),
          TextButton(onPressed: _updateBalance, child: const Text('Update')),

          const Divider(height: 30),

          TextField(
            controller: _transferController,
            enabled: !isGoalReached && goalAmount > 0,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Transfer Amount', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: (isGoalReached || goalAmount == 0) ? null : _transferToSavings,
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(45)),
            child: const Text('Move to Savings'),
          ),

          const SizedBox(height: 30),
          
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Goal History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          if (_history.isEmpty)
            const Text('No transfers yet.', style: TextStyle(color: Colors.grey))
          else
            ListView.builder(
              shrinkWrap: true, 
              physics: const NeverScrollableScrollPhysics(), 
              itemCount: _history.length,
              itemBuilder: (context, index) {
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.add_circle, color: Colors.green),
                    title: const Text('Transferred to Savings'),
                    trailing: Text('+\$${_history[index].toStringAsFixed(2)}', 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  ));
                },
              ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      TimelineScreen(onGoalSet: _setNewGoal, currentGoal: goalAmount, currentDays: goalDays),
      _buildHomeContent(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title), backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.timeline), label: 'Timeline'),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}