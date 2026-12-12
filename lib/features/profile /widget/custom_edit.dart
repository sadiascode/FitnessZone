import 'package:flutter/material.dart';

class CustomEdit extends StatefulWidget {
  final String title;
  final String? hintText;
  final Color fillColor;
  final TextEditingController? controller;
  final List<String>? dropdownItems;
  final String? selectedValue;
  final Function(String?)? onDropdownChanged;
  final bool obscureText;

  const CustomEdit({
    super.key,
    required this.title,
    this.hintText,
    this.controller,
    this.fillColor = const Color(0xFF1E1E24),
    this.dropdownItems,
    this.selectedValue,
    this.onDropdownChanged,
    this.obscureText = false,
  });

  @override
  State<CustomEdit> createState() => _CustomEditState();
}

class _CustomEditState extends State<CustomEdit> {
  String? _internalSelectedValue;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _internalSelectedValue = widget.selectedValue;
  }

  @override
  void didUpdateWidget(CustomEdit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue) {
      setState(() {
        _internalSelectedValue = widget.selectedValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 5),
        widget.dropdownItems != null
            ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 4),
          decoration: BoxDecoration(
            color: widget.fillColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: DropdownButton<String>(
            value: _internalSelectedValue,
            hint: Text(
              widget.hintText ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            isExpanded: true,
            underline: const SizedBox(),
            items: widget.dropdownItems!.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _internalSelectedValue = newValue;
              });
              if (widget.onDropdownChanged != null) {
                widget.onDropdownChanged!(newValue);
              }
            },
          ),
        )
            : TextField(
          controller: widget.controller,
          obscureText: widget.obscureText && !_isPasswordVisible,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            filled: true,
            fillColor: widget.fillColor,
            suffixIcon: widget.obscureText
                ? IconButton(
              icon: Icon(
                _isPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
                color: Colors.white70,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
            )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xff86CC55),
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xff86CC55),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }
}