import 'package:flutter_test/flutter_test.dart';
import 'package:wanderly/state/favorites_cubit.dart';

// Lab 8 Task 3.4 + 3.5 - no load(), so no phone storage
void main() {
  group('FavoritesCubit', () {
    test('starts with an empty set', () {
      final cubit = FavoritesCubit();
      expect(cubit.state, isEmpty);
      cubit.close();
    });

    test('toggle adds a name', () {
      final cubit = FavoritesCubit();
      cubit.toggle('Japan');
      expect(cubit.state, contains('Japan'));
      cubit.close();
    });

    test('toggling twice removes it', () {
      final cubit = FavoritesCubit();
      cubit.toggle('Japan');
      cubit.toggle('Japan');
      expect(cubit.state, isEmpty);
      cubit.close();
    });

    test('toggle emits a NEW set', () {
      final cubit = FavoritesCubit();
      final oldState = cubit.state;
      cubit.toggle('Italy');
      expect(identical(oldState, cubit.state), isFalse);
      cubit.close();
    });
  });
}
