import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  group('Task.isOverdue', () {
    test('is false on the due day itself', () {
      expect(milkTask.isOverdue(DateTime(2030, 1, 15, 23, 59)), isFalse);
    });

    test('is true the day after', () {
      expect(milkTask.isOverdue(DateTime(2030, 1, 16)), isTrue);
    });

    test('is false for a completed task', () {
      expect(reportTask.isOverdue(DateTime(2031)), isFalse);
    });
  });
}
