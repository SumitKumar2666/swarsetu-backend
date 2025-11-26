import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class LanguageSelector extends StatefulWidget {
  final String? selectedLanguage;
  final Function(String) onLanguageSelected;

  const LanguageSelector({
    Key? key,
    this.selectedLanguage,
    required this.onLanguageSelected,
  }) : super(key: key);

  @override
  State<LanguageSelector> createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  List<Language> _languages = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLanguages();
  }

  Future<void> _loadLanguages() async {
    final languages = await ApiService.getSupportedLanguages();
    setState(() {
      _languages = languages;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    return DropdownButtonFormField<String>(
      value: widget.selectedLanguage,
      decoration: const InputDecoration(
        labelText: 'Preferred Language',
        border: OutlineInputBorder(),
      ),
      items: _languages.map((Language language) {
        return DropdownMenuItem<String>(
          value: language.code,
          child: Text(language.name),
        );
      }).toList(),
      onChanged: (String? value) {
        if (value != null) {
          widget.onLanguageSelected(value);
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a language';
        }
        return null;
      },
    );
  }
}
