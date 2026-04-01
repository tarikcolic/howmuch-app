import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'main.dart'; 
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';

class SettingsScreen extends StatefulWidget {
  final String userName;
  final String? profileImagePath;
  final String currencySymbol;
  final String? passcode;
  final Function(String) onNameChanged;
  final Function(String) onImageChanged;
  final Function(String) onCurrencyChanged;
  final Function(String?) onPasscodeChanged;

  const SettingsScreen({
    super.key,
    required this.userName,
    this.profileImagePath,
    required this.currencySymbol,
    this.passcode,
    required this.onNameChanged,
    required this.onImageChanged,
    required this.onCurrencyChanged,
    required this.onPasscodeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userName);
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      widget.onImageChanged(image.path);
    }
  }

  void _showPasscodeDialog() {
    TextEditingController passController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Set / Reset Passcode"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter a 4-digit code. Leave blank to unset."),
            TextField(
              controller: passController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly], 
              decoration: const InputDecoration(hintText: "****"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (passController.text.isEmpty) {
                widget.onPasscodeChanged(null); 
              } else if (passController.text.length == 4) {
                widget.onPasscodeChanged(passController.text); 
              }
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      )
    );
  }

  void _showInviteDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Invite Friends"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Share this QR code or the link to download the app.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Image.asset(
              'assets/qr-howmuch-app-releases-tag-v1.0.0.png',
              height: 220,
              width: 220,
              fit: BoxFit.contain,
              // Fallback if image fails to load
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.broken_image, size: 50, color: Colors.grey);
              },
            ),
            const SizedBox(height: 20),
            const SelectableText(
              "https://github.com/tarikcolic/howmuch-app/releases/tag/v1.0.0",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.blue, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Close"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasValidImage = widget.profileImagePath != null && File(widget.profileImagePath!).existsSync();
    bool hasPasscode = widget.passcode != null && widget.passcode!.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _pickImage,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              backgroundImage: hasValidImage ? FileImage(File(widget.profileImagePath!)) : null,
              child: !hasValidImage ? const Icon(Icons.add_a_photo, size: 40) : null,
            ),
          ),
          const SizedBox(height: 10),
          const Text('Tap to change profile picture', style: TextStyle(color: Colors.grey, fontSize: 14)),
          
          const SizedBox(height: 40),

          const Align(alignment: Alignment.centerLeft, child: Text('Set your display name', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(border: OutlineInputBorder(), prefixIcon: Icon(Icons.badge)),
            onChanged: (value) {
              if (value.isNotEmpty) widget.onNameChanged(value);
            },
          ),

          const Divider(height: 30),

          const Align(alignment: Alignment.centerLeft, child: Text('Select display currency', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: widget.currencySymbol,
                items: const [
                  DropdownMenuItem(value: '\$', child: Text('\$ (USD / CAD / AUD)')),
                  DropdownMenuItem(value: '€', child: Text('€ (Euro)')),
                  DropdownMenuItem(value: '£', child: Text('£ (British Pound)')),
                  DropdownMenuItem(value: '¥', child: Text('¥ (Yen / Yuan)')),
                  DropdownMenuItem(value: '₹', child: Text('₹ (Indian Rupee)')),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) widget.onCurrencyChanged(newValue);
                },
              ),
            ),
          ),

          const Divider(height: 30),
          const Align(alignment: Alignment.centerLeft, child: Text('Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark Mode'),
            subtitle: const Text('Switch to a dark theme'),
            secondary: const Icon(Icons.dark_mode),
            value: themeNotifier.value,
            onChanged: (bool value) async {
              themeNotifier.value = value;
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isDarkMode', value);
            },
          ),

          const Divider(height: 30),
          const Align(alignment: Alignment.centerLeft, child: Text('Security & Privacy', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock),
            title: const Text('App Lock Passcode'),
            subtitle: Text(hasPasscode ? 'Passcode is enabled' : 'Require a 4-digit PIN on startup'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showPasscodeDialog,
          ),

          const Divider(height: 30),
          const Align(alignment: Alignment.centerLeft, child: Text('More', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
          
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.share),
            title: const Text('Invite Friends'),
            subtitle: const Text('Share app link or QR code'),
            onTap: _showInviteDialog,
          ),
          
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info),
            title: const Text('About'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutScreen()));
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About HowMuch')),
      body: const Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            Text('ℹ Version 1.0.1', style: TextStyle(fontSize: 24),),
            SizedBox(height: 20),
            Text('📈 HowMuch is a personal finance tracker designed to help you set savings goals, visualize your timeline, and reach your targets efficiently.', style: TextStyle(fontSize: 16), textAlign: TextAlign.justify,),
            SizedBox(height: 20),
            Text('📱 The app is free to download and currentrly only available for Android. The code is open-source and can be viewed in the GitHub repository. Visit "Invite friends" menu in Settings to find the repository.', style: TextStyle(fontSize: 16), textAlign: TextAlign.justify,),
            SizedBox(height: 20),
            Text('🔐 HowMuch is privacy focused. No photos are sent to any server and your balance, savings, and goals data is stored localy on the device. It also has basic security features like a passcode app lock.', style: TextStyle(fontSize: 16), textAlign: TextAlign.justify,),
            SizedBox(height: 20),
            Text('◢◤ Made with Flutter ◢◤'),
          ],
        ),
      ),
    );
  }
}