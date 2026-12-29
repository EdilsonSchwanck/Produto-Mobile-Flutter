import 'package:flutter/material.dart';

void mostrarAviso(BuildContext context, String texto, {bool erro = false}) {
  final cores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          texto,
          style: erro ? TextStyle(color: cores.onError) : null,
        ),
        backgroundColor: erro ? cores.error : null,
      ),
    );
}
