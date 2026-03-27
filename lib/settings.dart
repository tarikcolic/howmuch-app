import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'main.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final String userName;
  final String? profileImagePath;
  final String currencySymbol;
  final Function(String) onNameChanged;
  final Function(String) onImageChanged;
  final Function(String) onCurrencyChanged;

  const SettingsScreen({
    super.key,
    required this.userName,
    this.profileImagePath,
    required this.currencySymbol,
    required this.onNameChanged,
    required this.onImageChanged,
    required this.onCurrencyChanged,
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

  @override
  Widget build(BuildContext context) {
    bool hasValidImage = widget.profileImagePath != null && File(widget.profileImagePath!).existsSync();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          // Clickable pfp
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

          // Display Name Setting
          const Align(alignment: Alignment.centerLeft, child: Text('Set your display name', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                widget.onNameChanged(value);
              }
            },
          ),

          const Divider(height: 50),

          // Global App Theme Toggle
          SwitchListTile(
            title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Switch to a dark black-purple theme'),
            secondary: const Icon(Icons.dark_mode),
            value: themeNotifier.value,
            onChanged: (bool value) async {
              themeNotifier.value = value;
              
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isDarkMode', value); 
            },
          ),

          const Divider(height: 50),

          // Currency dropdown menu
          const Align(alignment: Alignment.centerLeft, child: Text('Select display currency', style: TextStyle(fontWeight: FontWeight.bold))),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: widget.currencySymbol,
                items: [
                  const DropdownMenuItem(value: '\$', child: Text('\$ (USD / CAD / AUD)')),
                  const DropdownMenuItem(value: '€', child: Text('€ (Euro)')),
                  const DropdownMenuItem(value: '£', child: Text('£ (British Pound)')),
                  const DropdownMenuItem(value: '¥', child: Text('¥ (Yen / Yuan)')),
                  const DropdownMenuItem(value: '₹', child: Text('₹ (Indian Rupee)')),
                ],
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    widget.onCurrencyChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}