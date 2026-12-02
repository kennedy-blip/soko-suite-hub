import 'package:flutter_test/flutter_test.dart';
import 'package:soko_suite_hub/models/app_entry.dart';

void main() {
  test('the portfolio starts with a usable app catalog', () {
    expect(seedApps(), isNotEmpty);
  });
}
