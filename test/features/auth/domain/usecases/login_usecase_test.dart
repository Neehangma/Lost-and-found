import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/auth/domain/entities/auth_entity.dart';
import 'package:lost_n_found/features/auth/domain/repositories/auth_repository.dart';
import 'package:lost_n_found/features/auth/domain/usecases/login_usecase.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements IAuthRepository {}

void main() {
  late LoginUsecase usecase;
  late MockAuthRepository repository;

  const correctEmail = 'neehangma@gmail.com';
  const correctPassword = 'neehangma2026';
  const returnUser = AuthEntity(
    email: correctEmail,
    fullName: 'Neehangma',
    username: 'neehangma',
  );

  setUp(() {
    repository = MockAuthRepository();
    usecase = LoginUsecase(authRepository: repository);
  });

  test('should return auth entity when credentials are correct', () async {
    // Arrange
    when(
      () => repository.login(correctEmail, correctPassword),
    ).thenAnswer((_) async => const Right(returnUser));

    // Act
    final result = await usecase.call(
      const LoginUsecaseParams(email: correctEmail, password: correctPassword),
    );

    // Assert
    expect(result, equals(const Right<dynamic, AuthEntity>(returnUser)));
    verify(() => repository.login(correctEmail, correctPassword)).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository login fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'invalid credentials');
    when(
      () => repository.login(correctEmail, correctPassword),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const LoginUsecaseParams(email: correctEmail, password: correctPassword),
    );

    // Assert
    expect(result, equals(const Left<Failure, AuthEntity>(failure)));
    verify(() => repository.login(correctEmail, correctPassword)).called(1);
    verifyNoMoreInteractions(repository);
  });
}
