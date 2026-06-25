import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/auth/domain/usecases/login_usecase.dart';
import 'package:lost_n_found/features/auth/domain/usecases/register_usecase.dart';
import 'package:lost_n_found/features/auth/presentation/pages/login_page.dart';
import 'package:mocktail/mocktail.dart';

class MockRegisterUsecase extends Mock implements RegisterUsecase {}

class MockLoginUsecase extends Mock implements LoginUsecase {}

void main() {
  late MockRegisterUsecase mockRegisterUsecase;
  late MockLoginUsecase mockLoginUsecase;

  setUpAll(() {
    registerFallbackValue(
      const LoginUsecaseParams(
        email: 'fallback@example.com',
        password: 'password',
      ),
    );
  });

  setUp(() {
    mockRegisterUsecase = MockRegisterUsecase();
    mockLoginUsecase = MockLoginUsecase();
  });

  Widget buildSubject() {
    return ProviderScope(
      overrides: [
        registerUsecaseProvider.overrideWithValue(mockRegisterUsecase),
        loginUsecaseProvider.overrideWithValue(mockLoginUsecase),
      ],
      child: const MaterialApp(home: LoginPage()),
    );
  }

  testWidgets('should show login page content', (tester) async {
    await tester.pumpWidget(buildSubject());

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Sign in to continue'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });

  testWidgets('should show validation messages for empty form', (tester) async {
    await tester.pumpWidget(buildSubject());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    verifyNever(() => mockLoginUsecase.call(any()));
  });

  testWidgets('should call login usecase when form is valid', (tester) async {
    // Arrange
    when(
      () => mockLoginUsecase.call(any()),
    ).thenAnswer((_) async => const Left(ApiFailure(message: 'failed')));

    await tester.pumpWidget(buildSubject());

    // Act
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'neehangma@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'neehangma2026',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    // Assert
    verify(
      () => mockLoginUsecase.call(
        const LoginUsecaseParams(
          email: 'neehangma@gmail.com',
          password: 'neehangma2026',
        ),
      ),
    ).called(1);
  });
}
