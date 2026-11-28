import 'package:get/get.dart';

/// GetX translations backed by the JSON-sourced language maps.
class Messages extends Translations {
  Messages({required this.languages});

  final Map<String, Map<String, String>> languages;

  @override
  Map<String, Map<String, String>> get keys => languages;
}
