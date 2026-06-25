import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/auth/domain/entities/auth_entity.dart';
import 'package:lost_n_found/features/auth/domain/repositories/auth_repository.dart';
import 'package:lost_n_found/features/auth/domain/usecases/register_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

void main() {
  late RegisterUsecase usecase;
  late MockAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(
      const AuthEntity(
        email: 'fallback@example.com',
        fullName: 'Fallback User',
        username: 'fallback',
      ),
    );
  });

  setUp(() {
    repository = MockAuthRepository();
    usecase = RegisterUsecase(authRepository: repository);
  });

  test('should return true when registration is successful', () async {
    // Arrange
    when(
      () => repository.register(any()),
    ).thenAnswer((_) async => const Right(true));

    // Act
    final result = await usecase.call(
      const RegisterUsecaseParams(
        fullName: 'Neehangma Rai',
        email: 'neehangma@gmail.com',
        phoneNumber: '9800000000',
        batchId: 'batch-1',
        username: 'neehangma',
        password: 'neehangma2026',
      ),
    );

    // Assert
    expect(result, equals(const Right<dynamic, bool>(true)));
    verify(
      () => repository.register(
        const AuthEntity(
          fullName: 'Neehangma Rai',
          email: 'neehangma@gmail.com',
          phoneNumber: '9800000000',
          batchId: 'batch-1',
          username: 'neehangma',
          password: 'neehangma2026',
        ),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository registration fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'registration failed');
    when(
      () => repository.register(any()),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const RegisterUsecaseParams(
        fullName: 'Neehangma Rai',
        email: 'neehangma@gmail.com',
        phoneNumber: '9800000000',
        batchId: 'batch-1',
        username: 'neehangma',
        password: 'neehangma2026',
      ),
    );

    // Assert
    expect(result, equals(const Left<Failure, bool>(failure)));
    verify(
      () => repository.register(
        const AuthEntity(
          fullName: 'Neehangma Rai',
          email: 'neehangma@gmail.com',
          phoneNumber: '9800000000',
          batchId: 'batch-1',
          username: 'neehangma',
          password: 'neehangma2026',
        ),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });
}
