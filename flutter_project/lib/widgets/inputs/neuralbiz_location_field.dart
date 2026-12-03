import 'package:flutter/material.dart';

import 'neuralbiz_text_field.dart';

class NeuralBizLocationField extends StatelessWidget {
  const NeuralBizLocationField({
    super.key,
    this.controller,
    this.labelText = 'Location',
    this.hintText = 'Enter a city or region',
    this.onChanged,
  });

  final TextEditingController? controller;
  final String labelText;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return NeuralBizTextField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      prefixIcon: Icons.location_on_outlined,
      onChanged: onChanged,
    );
  }
}
