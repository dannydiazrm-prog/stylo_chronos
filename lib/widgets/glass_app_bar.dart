import 'dart:ui';
import 'package:flutter/material.dart';

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  const GlassAppBar({
    super.key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0), // El nivel de desenfoque
        child: AppBar(
          backgroundColor: const Color(0xFF010101).withOpacity(0.75), // Negro semi-transparente
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: automaticallyImplyLeading,
          iconTheme: const IconThemeData(color: Color(0xFFC6A66A)),
          title: title,
          actions: actions,
          shape: const Border(
            bottom: BorderSide(color: Color(0xFFC6A66A), width: 0.5), // Línea dorada fina en el borde
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}