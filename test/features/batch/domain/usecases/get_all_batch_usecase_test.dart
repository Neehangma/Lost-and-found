import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/usecases/get_all_batch_usecase.dart';
import 'package:mocktail/mocktail.dart';

import 'my_mocks.mock.dart';

void main() {
  late GetAllBatchUsecase usecase;
  late MockBatchRepository repository;

  setUp(() {
    repository = MockBatchRepository();
    usecase = GetAllBatchUsecase(batchRepository: repository);
  });

  test(
    'should return list of batch entities when call is successful',
    () async {
      // Arrange
      const batches = [
        BatchEntity(batchName: '36-B'),
        BatchEntity(batchName: '36-A'),
      ];
      when(
        () => repository.getAllBatches(),
      ).thenAnswer((_) async => const Right(batches));

      // Act
      final result = await usecase.call();

      // Assert
      expect(result, equals(const Right<dynamic, List<BatchEntity>>(batches)));
      verify(() => repository.getAllBatches()).called(1);
      verifyNoMoreInteractions(repository);
    },
  );
}
