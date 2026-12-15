import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/scan/presentation/scan_screen.dart';
import 'theme.dart';

class FindMyBTApp extends StatelessWidget {
  const FindMyBTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'FindMyBT',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const ScanScreen(),
      ),
    );
  }
}
