import 'package:flutter_test/flutter_test.dart';
import 'package:you_and_me/Services/auth_service.dart';

void main() {
  test('only dynamics with nobody else lose their files', () {
    final rows = <Map<String, dynamic>>[
      {'dynamic_id': 'alone', 'user_id': 'me'},
      {'dynamic_id': 'shared', 'user_id': 'me'},
      {'dynamic_id': 'shared', 'user_id': 'partner'},
      {'dynamic_id': 'foreign', 'user_id': 'partner'},
    ];
    expect(soleDynamics(rows, 'me'), {'alone'});
  });
}
