import 'package:anamarjorie/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('debug builds use the hosted API unless a server is specified', () {
    const override = String.fromEnvironment('BASE_URL');
    expect(
      app.baseUrl,
      override.isEmpty ? 'https://app-ana.sobhoy.com/api/v1' : override,
    );
  });
}
