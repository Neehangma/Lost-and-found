import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/usecases/create_batch_usecase.dart';
import 'package:mocktail/mocktail.dart';

import 'my_mocks.mock.dart';

void main() {
  late CreateBatchUsecase usecase;
  late MockBatchRepository repository;

  setUpAll(() {
    registerFallbackValue(const BatchEntity(batchName: '36-B'));
  });

  setUp(() {
    repository = MockBatchRepository();
    usecase = CreateBatchUsecase(batchRepositiy: repository);
  });

  test('should return true when batch is created successfully', () async {
    // Arrange
    when(
      () => repository.createBatch(any()),
    ).thenAnswer((_) async => const Right(true));

    // Act
    final result = await usecase.call(
      const CreateBatchUsecaseParams(batchName: '36-B'),
    );

    // Assert
    expect(result, equals(const Right<dynamic, bool>(true)));
    verify(
      () => repository.createBatch(
        const BatchEntity(batchName: '36-B', status: 'active'),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });
  test('should return failure when repository fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'test');
    when(
      () => repository.createBatch(any()),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const CreateBatchUsecaseParams(batchName: '36-B'),
    );

    // Assert
    expect(result, equals(const Left<Failure, bool>(failure)));
    verify(
      () => repository.createBatch(
        const BatchEntity(batchName: '36-B', status: 'active'),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });
}
