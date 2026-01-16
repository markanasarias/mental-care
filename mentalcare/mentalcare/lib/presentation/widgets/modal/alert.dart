import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';

void showSuccessAlert(BuildContext context, String message) {
  Flushbar(
    margin: const EdgeInsets.all(16),
    borderRadius: BorderRadius.circular(12),
    backgroundColor: Colors.green[400]!,
    messageText: Row(
      children: [
        Icon(Icons.check_circle, color: Colors.white),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ],
    ),
    duration: const Duration(seconds: 3),
    flushbarPosition: FlushbarPosition.TOP,
    mainButton: IconButton(
      icon: const Icon(Icons.close, color: Colors.white),
      onPressed: () {
        Navigator.of(context).pop();
      },
    ),
  ).show(context);
}
