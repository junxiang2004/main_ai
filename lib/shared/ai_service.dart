import 'models.dart';

class AiService {
  final String endpoint;
  const AiService({this.endpoint = ''});

  // Reserved UML interface. No API request or credentials in this version.
  Future<AiResult> analyze(List<String> eventIds) async {
    throw UnimplementedError('AI is not connected yet.');
  }
}
