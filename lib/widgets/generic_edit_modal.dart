import 'package:flutter/material.dart';
import '../utilities/themes.dart';

class GenericEditModal extends StatefulWidget {
  final String title;
  final String hintText;
  final String suffixText;
  final String initialValue;
  final TextInputType keyboardType;
  final Function(String) onSave;

  const GenericEditModal({
    super.key,
    required this.title,
    this.hintText = '',
    this.suffixText = '',
    this.initialValue = '',
    this.keyboardType = TextInputType.text,
    required this.onSave,
  });

  @override
  State<GenericEditModal> createState() => _GenericEditModalState();
}

class _GenericEditModalState extends State<GenericEditModal> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // This ensures the modal sits above the keyboard
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 25,
        right: 25,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _controller,
            keyboardType: widget.keyboardType,
            autofocus: true, // Opens keyboard automatically
            decoration: InputDecoration(
              hintText: widget.hintText,
              suffixText: widget.suffixText,
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: () {
                widget.onSave(_controller.text);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('SAVE CHANGES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}