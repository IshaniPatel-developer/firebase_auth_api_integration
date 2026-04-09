import 'dart:io';

void main() {
  final dir = Directory('lib/features');
  for (var file in dir.listSync(recursive: true)) {
    if (file is File && file.path.endsWith('.dart')) {
      var content = file.readAsStringSync();
      // Increase relative path jumps by one level since we moved from lib/x to lib/features/folder/x
      content = content.replaceAll("'../../core/", "'../../../core/");
      content = content.replaceAll("'../entities/", "'../../domain/entities/");
      content = content.replaceAll("'../models/", "'../../data/models/");
      content = content.replaceAll(
        "'../repositories/",
        "'../../domain/repositories/",
      );
      content = content.replaceAll(
        "'../datasources/",
        "'../../data/datasources/",
      );
      content = content.replaceAll("'../bloc/", "'../../presentation/bloc/");
      content = content.replaceAll(
        "'sign_up_page.dart'",
        "'../pages/sign_up_page.dart'",
      );
      file.writeAsStringSync(content);
    }
  }
}
