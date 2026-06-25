import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/auth/domain/repositories/auth_repository.dart';
import 'package:lost_n_found/features/auth/domain/usecases/logout_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

void main() {
  late LogoutUsecase usecase;
  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    usecase = LogoutUsecase(authRepository: repository);
  });

  test('should return true when logout is successful', () async {
    // Arrange
    when(() => repository.logout()).thenAnswer((_) async => const Right(true));

    // Act
    final result = await usecase.call();

    // Assert
    expect(result, equals(const Right<dynamic, bool>(true)));
    verify(() => repository.logout()).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository logout fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'logout failed');
    when(
      () => repository.logout(),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call();

    // Assert
    expect(result, equals(const Left<Failure, bool>(failure)));
    verify(() => repository.logout()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
