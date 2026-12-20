import 'dart:io';

import 'package:movie_catalog/movie_catalog.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await MovieCli().run(arguments);
}
