import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/features/auth/domain/usecases/login_usecase.dart';
import 'package:lost_n_found/features/auth/domain/usecases/register_usecase.dart';
import 'package:lost_n_found/features/auth/presentation/pages/signup_page.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/presentation/state/batch_state.dart';
import 'package:lost_n_found/features/batch/presentation/view_model/batch_view_model.dart';
import 'package:mocktail/mocktail.dart';

class MockRegisterUsecase extends Mock implements RegisterUsecase {}

class MockLoginUsecase extends Mock implements LoginUsecase {}

class TestBatchViewModel extends BatchViewModel {
  @override
  BatchState build() {
    return const BatchState(
      status: BatchStatus.loaded,
      batches: [
        BatchEntity(batchId: 'batch-1', batchName: '36-B', status: 'active'),
        BatchEntity(batchId: 'batch-2', batchName: '36-A', status: 'active'),
      ],
    );
  }

  @override
  Future<void> getAllBatches() async {}
}

void main() {
  late MockRegisterUsecase mockRegisterUsecase;
  late MockLoginUsecase mockLoginUsecase;

  setUpAll(() {
    registerFallbackValue(
      const RegisterUsecaseParams(
        fullName: 'Fallback User',
        email: 'fallback@example.com',
        username: 'fallback',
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
        batchViewModelProvider.overrideWith(TestBatchViewModel.new),
      ],
      child: const MaterialApp(home: SignupPage()),
    );
  }

  Future<void> pumpSubject(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(buildSubject());
    await tester.pump();
  }

  testWidgets('should show signup page content', (tester) async {
    await pumpSubject(tester);

    expect(find.text('Join Us Today'), findsOneWidget);
    expect(find.text('Create your account to get started'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Already have an account? '), findsOneWidget);
  });

  testWidgets('should show terms error before validation', (tester) async {
    await pumpSubject(tester);

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Please agree to the Terms & Conditions'), findsOneWidget);
    verifyNever(() => mockRegisterUsecase.call(any()));
  });

  testWidgets('should show validation messages for empty form', (tester) async {
    await pumpSubject(tester);

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter phone number'), findsOneWidget);
    expect(find.text('Please select your batch'), findsOneWidget);
    expect(find.text('Please enter a password'), findsOneWidget);
    expect(find.text('Please confirm your password'), findsOneWidget);
    verifyNever(() => mockRegisterUsecase.call(any()));
  });

  testWidgets('should call register usecase when form is valid', (
    tester,
  ) async {
    // Arrange
    when(
      () => mockRegisterUsecase.call(any()),
    ).thenAnswer((_) async => const Right(true));

    await pumpSubject(tester);

    // Act
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Neehangma Rai',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'neehangma@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '9800000000',
    );

    final batchDropdown = find.byType(DropdownButtonFormField<String>).at(1);
    await tester.ensureVisible(batchDropdown);
    await tester.tap(batchDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('36-B').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'neehangma2026',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'neehangma2026',
    );
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump(const Duration(seconds: 3));

    // Assert
    verify(
      () => mockRegisterUsecase.call(
        const RegisterUsecaseParams(
          fullName: 'Neehangma Rai',
          email: 'neehangma@gmail.com',
          phoneNumber: '+9779800000000',
          batchId: 'batch-1',
          username: 'Neehangma Rai',
          password: 'neehangma2026',
        ),
      ),
    ).called(1);
  });
}
