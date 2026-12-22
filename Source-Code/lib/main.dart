import 'package:flutter/material.dart';

import 'app.dart';
import 'services/aquapet_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await AquapetRepository.create();
  runApp(AquapetApp(repository: repository));
}
