import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/batch/domain/usecases/delete_batch_usecase.dart';
import 'package:mocktail/mocktail.dart';

import 'my_mocks.mock.dart';

void main() {
  late DeleteBatchUsecase usecase;
  late MockBatchRepository repository;

  setUp(() {
    repository = MockBatchRepository();
    usecase = DeleteBatchUsecase(batchRepository: repository);
  });

  test('should return true when batch is deleted successfully', () async {
    // Arrange
    when(
      () => repository.deleteBatch('batch-1'),
    ).thenAnswer((_) async => const Right(true));

    // Act
    final result = await usecase.call(
      const DeleteBatchUsecaseParams(batchId: 'batch-1'),
    );

    // Assert
    expect(result, equals(const Right<dynamic, bool>(true)));
    verify(() => repository.deleteBatch('batch-1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'test');
    when(
      () => repository.deleteBatch('batch-1'),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    final result = await usecase.call(
      const DeleteBatchUsecaseParams(batchId: 'batch-1'),
    );

    // Assert
    expect(result, equals(const Left<Failure, bool>(failure)));
    verify(() => repository.deleteBatch('batch-1')).called(1);
    verifyNoMoreInteractions(repository);
  });
}
