import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/usecases/update_batch_usercase.dart';
import 'package:mocktail/mocktail.dart';

import 'my_mocks.mock.dart';

void main() {
  late UpdateBatchUsercase usecase;
  late MockBatchRepository repository;

  setUpAll(() {
    registerFallbackValue(const BatchEntity(batchName: 'fallback'));
  });

  setUp(() {
    repository = MockBatchRepository();
    usecase = UpdateBatchUsercase(batchRepository: repository);
  });

  test('should return true when batch is updated successfully', () async {
    // Arrange
    when(
      () => repository.updateBatch(any()),
    ).thenAnswer((_) async => const Right(true));

    // Act
    final result = await usecase.call(
      const UpdateBatchUsercaseParams(
        batchId: 'batch-1',
        batchName: '36-B',
        status: 'active',
      ),
    );

    // Assert
    expect(result, equals(const Right<dynamic, bool>(true)));
    verify(
      () => repository.updateBatch(
        const BatchEntity(
          batchId: 'batch-1',
          batchName: '36-B',
          status: 'active',
        ),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'test');
    when(
      () => repository.updateBatch(any()),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const UpdateBatchUsercaseParams(
        batchId: 'batch-1',
        batchName: '36-B',
        status: 'active',
      ),
    );

    // Assert
    expect(result, equals(const Left<Failure, bool>(failure)));
    verify(
      () => repository.updateBatch(
        const BatchEntity(
          batchId: 'batch-1',
          batchName: '36-B',
          status: 'active',
        ),
      ),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });
}
