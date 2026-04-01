import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'timeline.dart';
import 'settings.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';

final ValueNotifier<bool> themeNotifier = ValueNotifier(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
//  await prefs.clear();
  final bool savedTheme = prefs.getBool('isDarkMode') ?? false;
  themeNotifier.value = savedTheme;
  
  runApp(MyApp(prefs: prefs));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  const MyApp({super.key, required this.prefs});

  @override
Widget build(BuildContext context) {
  return ValueListenableBuilder<bool>(
    valueListenable: themeNotifier,
    builder: (context, isDark, child) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        // LIGHT THEME
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.lightBlue,
            primary: Colors.pinkAccent,
            brightness: Brightness.light,
          ),
          textTheme: GoogleFonts.robotoTextTheme(ThemeData.light().textTheme),
        ),
        // DARK THEME
        darkTheme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF131314),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            surface: const Color(0xFF131314),
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.robotoTextTheme(ThemeData.dark().textTheme),
        ),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        home: MyHomePage(prefs: prefs),
      );
    },
  );
}
}

class MyHomePage extends StatefulWidget {
  final SharedPreferences prefs;
  const MyHomePage({super.key, required this.prefs});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Application State
  double? balance; 
  double savings = 0.00;
  double totalSavings = 0.00;
  double goalAmount = 0.00;
  int goalDays = 0;
  List<String> _history = []; 

  // Settings State
  String userName = "User";
  String? profileImagePath;
  String currencySymbol = '\$';
  String? passcode;
  bool isUnlocked = false;

  int _selectedIndex = 1;
  final TextEditingController _transferController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _passcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  void _loadSavedData() {
    setState(() {
      if (widget.prefs.containsKey('balance')) {
        balance = widget.prefs.getDouble('balance');
      }
      totalSavings = widget.prefs.getDouble('totalSavings') ?? 0.00;
      userName = widget.prefs.getString('userName') ?? "User";
      profileImagePath = widget.prefs.getString('profileImagePath');
      currencySymbol = widget.prefs.getString('currencySymbol') ?? '\$';
      passcode = widget.prefs.getString('passcode');
      
      goalAmount = widget.prefs.getDouble('goalAmount') ?? 0.00;
      goalDays = widget.prefs.getInt('goalDays') ?? 0;
      savings = widget.prefs.getDouble('savings') ?? 0.00;
      _history = widget.prefs.getStringList('history') ?? [];

      if (passcode == null || passcode!.isEmpty) {
        isUnlocked = true;
      }
    });
  }

  void _saveData() {
    if (balance != null) widget.prefs.setDouble('balance', balance!);
    widget.prefs.setDouble('totalSavings', totalSavings);
    widget.prefs.setDouble('goalAmount', goalAmount);
    widget.prefs.setInt('goalDays', goalDays);
    widget.prefs.setDouble('savings', savings);
    widget.prefs.setStringList('history', _history);
  }

  void _saveSettings() {
    widget.prefs.setString('userName', userName);
    if (profileImagePath != null) widget.prefs.setString('profileImagePath', profileImagePath!);
    widget.prefs.setString('currencySymbol', currencySymbol);
    if (passcode != null) {
      widget.prefs.setString('passcode', passcode!);
    } else {
      widget.prefs.remove('passcode');
    }
  }

  void _setInitialBalance() {
    double? initialBal = double.tryParse(_balanceController.text);
    if (initialBal != null && initialBal >= 0) {
      setState(() => balance = initialBal);
      _saveData();
      _balanceController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _setNewGoal(double money, int days) {
    setState(() {
      goalAmount = money;
      goalDays = days;
      savings = 0.00;      
      _history = [];       
    });
    _saveData();
  }

  void _cancelGoal() {
    setState(() {
      balance = (balance ?? 0) + savings;
      totalSavings -= savings; // Revert the total savings
      if (totalSavings < 0) totalSavings = 0; // Prevent negative
      goalAmount = 0;
      goalDays = 0;
      savings = 0;
      _history.clear();
    });
    _saveData();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Goal Cancelled"),
        content: const Text("Your funds have been restored from your savings back to your balance."),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
      )
    );
  }

  void _resetTotalSavings() {
    setState(() {
      totalSavings = 0.00;
    });
    _saveData();
  }

  void _showBalanceDialog() {
    final TextEditingController adjustController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Adjust Balance'),
        content: TextField(
          controller: adjustController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Amount ($currencySymbol)'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              double? amount = double.tryParse(adjustController.text);
              if (amount != null && amount > 0 && balance != null) {
                if (balance! - amount < 0) {
                  Navigator.pop(ctx);
                  _showInsufficientFundsDialog();
                  return;
                }
                setState(() => balance = balance! - amount);
                _saveData();
              }
              Navigator.pop(ctx);
            },
            child: const Text('Subtract', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              double? amount = double.tryParse(adjustController.text);
              if (amount != null && amount > 0) {
                setState(() => balance = (balance ?? 0) + amount);
                _saveData();
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showInsufficientFundsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Insufficient Balance"),
        content: const Text("You do not have enough funds in your balance to complete this action."),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("OK"))],
      )
    );
  }

  void _transferToSavings() {
    if (goalAmount <= 0) return;
    double? amount = double.tryParse(_transferController.text);

    if (amount != null && amount > 0) {
      if (amount > (balance ?? 0)) {
        _showInsufficientFundsDialog();
        return;
      }
      setState(() {
        balance = balance! - amount;
        savings += amount;
        totalSavings += amount; 
        _history.insert(0, amount.toStringAsFixed(2)); 
      });
      _saveData();
      _transferController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  Widget _buildLockScreen() {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, size: 80, color: Colors.grey),
              const SizedBox(height: 20),
              const Text('Enter Passcode', style: TextStyle(fontSize: 22)),
              const SizedBox(height: 20),
              TextField(
                controller: _passcodeController,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                textAlign: TextAlign.center,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(border: OutlineInputBorder()),
                onChanged: (val) {
                  if (val == passcode) {
                    setState(() {
                      isUnlocked = true;
                      _passcodeController.clear();
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetupScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Welcome to HowMuch!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('To get started, please enter your current available balance.', textAlign: TextAlign.center),
            const SizedBox(height: 30),
            TextField(
              controller: _balanceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Initial Balance ($currencySymbol)', border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _setInitialBalance,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text('Start Tracking'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    double displaySavings = savings > goalAmount ? goalAmount : savings;
    double progress = (goalAmount > 0) ? (displaySavings / goalAmount).clamp(0.0, 1.0) : 0.0;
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
                          color: isGoalReached ? Colors.green : Theme.of(context).colorScheme.primary,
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
                        Text('$currencySymbol${displaySavings.toStringAsFixed(2)} of $currencySymbol${goalAmount.toStringAsFixed(2)}', 
                          style: TextStyle(fontSize: 18, color: isGoalReached ? Colors.green : Theme.of(context).colorScheme.primary)),
                        if (goalDays > 0) Text('Timeframe: $goalDays Days', style: const TextStyle(fontSize: 12)),
                        if (!isGoalReached && goalAmount > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text('Add $currencySymbol${remainingNeeded.toStringAsFixed(2)} more to finish', 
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
          
          GestureDetector(
            onTap: _showBalanceDialog,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Balance: $currencySymbol${balance!.toStringAsFixed(2)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 18, color: Colors.grey),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('So far you\'ve saved: $currencySymbol${totalSavings.toStringAsFixed(2)}', 
                style: const TextStyle(fontSize: 16, color: Colors.blueGrey)),
              IconButton(
                icon: const Icon(Icons.refresh, size: 16, color: Colors.redAccent),
                onPressed: _resetTotalSavings,
                tooltip: "Reset my savings",
              )
            ],
          ),
          
          const Divider(height: 30),

          TextField(
            controller: _transferController,
            enabled: goalAmount > 0,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            //inputFormatters: [FilteringTextInputFormatter.digitsOnly], // digit-only constraint but limits to whole number values
            decoration: const InputDecoration(labelText: 'Transfer Amount', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: (goalAmount == 0) ? null : _transferToSavings,
            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(45)),
            child: const Text('Move to Savings'),
          ),

          const SizedBox(height: 30),
          
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Savings History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    trailing: Text('+$currencySymbol${_history[index]}', 
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isUnlocked) {
      return _buildLockScreen();
    }

    bool hasValidImage = profileImagePath != null && File(profileImagePath!).existsSync();

    final List<Widget> pages = [
      TimelineScreen(
        onGoalSet: _setNewGoal, 
        onCancelGoal: _cancelGoal, // Passed down to the timeline
        currentGoal: goalAmount, 
        currentDays: goalDays, 
        currencySymbol: currencySymbol
      ),
      balance == null ? _buildSetupScreen() : _buildHomeContent(),
      SettingsScreen(
        userName: userName,
        profileImagePath: profileImagePath,
        currencySymbol: currencySymbol,
        passcode: passcode,
        onNameChanged: (newName) {
          setState(() => userName = newName);
          _saveSettings();
        },
        onImageChanged: (newPath) {
          setState(() => profileImagePath = newPath);
          _saveSettings();
        },
        onCurrencyChanged: (newSymbol) {
          setState(() => currencySymbol = newSymbol);
          _saveSettings();
        },
        onPasscodeChanged: (newPasscode) {
          setState(() => passcode = newPasscode);
          _saveSettings();
        }
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundImage: hasValidImage ? FileImage(File(profileImagePath!)) : null,
              child: !hasValidImage ? const Icon(Icons.person, size: 20) : null,
            ),
            const SizedBox(width: 10),
            Text('Hello, $userName!', style: const TextStyle(fontSize: 18)),
          ],
        ),
        actions: balance == null 
            ? null 
            : [
                IconButton(
                  icon: const Icon(Icons.settings),
                  onPressed: () {
                    setState(() {
                      _selectedIndex = 2; // Jump to settings tab
                    });
                  },
                )
              ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: balance == null ? null : BottomNavigationBar( 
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