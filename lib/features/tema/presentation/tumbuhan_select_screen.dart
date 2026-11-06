import 'package:flutter/material.dart';
import '../data/tema_data_repository.dart';
import 'tema_item_select_screen.dart';

class TumbuhanSelectScreen extends StatelessWidget {
  const TumbuhanSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const TemaItemSelectScreen(temaType: TemaType.tumbuhan);
  }
}
