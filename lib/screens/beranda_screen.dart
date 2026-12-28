import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/kost_provider.dart';
import '../ui/discovery.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KostProvider>().loadAllKosts();
    });
  }

  @override
  Widget build(BuildContext context) => const Discovery(home: true);
}
