import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/usecases/get_batch_byid_usecase.dart';
import 'package:mocktail/mocktail.dart';

import 'my_mocks.mock.dart';

void main() {
  late GetBatchByIdUsecase usecase;
  late MockBatchRepository repository;

  setUp(() {
    repository = MockBatchRepository();
    usecase = GetBatchByIdUsecase(batchRepository: repository);
  });

  test('should return batch entity when batch is found', () async {
    // Arrange
    const batch = BatchEntity(
      batchId: 'batch-1',
      batchName: '36-B',
      status: 'active',
    );
    when(
      () => repository.getBatchById('batch-1'),
    ).thenAnswer((_) async => const Right(batch));

    // Act
    final result = await usecase.call(
      const GetBatchByIdUsecaseParams(batchId: 'batch-1'),
    );

    // Assert
    expect(result, equals(const Right<dynamic, BatchEntity>(batch)));
    verify(() => repository.getBatchById('batch-1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'test');
    when(
      () => repository.getBatchById('batch-1'),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const GetBatchByIdUsecaseParams(batchId: 'batch-1'),
    );

    // Assert
    expect(result, equals(const Left<Failure, BatchEntity>(failure)));
    verify(() => repository.getBatchById('batch-1')).called(1);
    verifyNoMoreInteractions(repository);
  });
}
