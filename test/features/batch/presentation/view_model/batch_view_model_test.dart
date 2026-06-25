import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/usecases/create_batch_usecase.dart';
import 'package:lost_n_found/features/batch/domain/usecases/get_all_batch_usecase.dart';
import 'package:lost_n_found/features/batch/domain/usecases/update_batch_usercase.dart';
import 'package:lost_n_found/features/batch/presentation/state/batch_state.dart';
import 'package:lost_n_found/features/batch/presentation/view_model/batch_view_model.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAllBatchUsecase extends Mock implements GetAllBatchUsecase {}

class MockCreateBatchUsecase extends Mock implements CreateBatchUsecase {}

class MockUpdateBatchUsecase extends Mock implements UpdateBatchUsercase {}

void main() {
  late ProviderContainer container;
  late MockGetAllBatchUsecase mockGetAllBatchUsecase;
  late MockCreateBatchUsecase mockCreateBatchUsecase;
  late MockUpdateBatchUsecase mockUpdateBatchUsecase;

  setUpAll(() {
    registerFallbackValue(
      const CreateBatchUsecaseParams(batchName: 'fallback'),
    );
    registerFallbackValue(
      const UpdateBatchUsercaseParams(
        batchId: 'fallback-id',
        batchName: 'fallback',
      ),
    );
  });

  setUp(() {
    mockGetAllBatchUsecase = MockGetAllBatchUsecase();
    mockCreateBatchUsecase = MockCreateBatchUsecase();
    mockUpdateBatchUsecase = MockUpdateBatchUsecase();

    container = ProviderContainer(
      overrides: [
        getAllBatchUsecaseProvider.overrideWithValue(mockGetAllBatchUsecase),
        createBatchUsecaseProvider.overrideWithValue(mockCreateBatchUsecase),
        updateBatchUsecaseProvider.overrideWithValue(mockUpdateBatchUsecase),
      ],
    );
    addTearDown(container.dispose);
  });

  test('initial state should be BatchState initial', () {
    final state = container.read(batchViewModelProvider);

    expect(state.status, BatchStatus.initial);
    expect(state.batches, isEmpty);
    expect(state.errorMessage, isNull);
  });

  test('getAllBatches should load batches when usecase succeeds', () async {
    // Arrange
    const batches = [
      BatchEntity(batchId: 'batch-1', batchName: '36-B', status: 'active'),
    ];
    when(
      () => mockGetAllBatchUsecase.call(),
    ).thenAnswer((_) async => const Right(batches));

    // Act
    final future = container
        .read(batchViewModelProvider.notifier)
        .getAllBatches();

    expect(container.read(batchViewModelProvider).status, BatchStatus.loading);

    await future;

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.loaded);
    expect(state.batches, batches);
    verify(() => mockGetAllBatchUsecase.call()).called(1);
  });

  test('getAllBatches should set error when usecase fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'failed to load batches');
    when(
      () => mockGetAllBatchUsecase.call(),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    await container.read(batchViewModelProvider.notifier).getAllBatches();

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.error);
    expect(state.errorMessage, failure.message);
    verify(() => mockGetAllBatchUsecase.call()).called(1);
  });

  test('createBatch should set loaded status when usecase succeeds', () async {
    // Arrange
    when(
      () => mockCreateBatchUsecase.call(any()),
    ).thenAnswer((_) async => const Right(true));

    // Act
    await container.read(batchViewModelProvider.notifier).createBatch('36-B');

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.loaded);
    verify(
      () => mockCreateBatchUsecase.call(
        const CreateBatchUsecaseParams(batchName: '36-B'),
      ),
    ).called(1);
  });

  test('createBatch should set error when usecase fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'failed to create batch');
    when(
      () => mockCreateBatchUsecase.call(any()),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    await container.read(batchViewModelProvider.notifier).createBatch('36-B');

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.error);
    expect(state.errorMessage, failure.message);
    verify(
      () => mockCreateBatchUsecase.call(
        const CreateBatchUsecaseParams(batchName: '36-B'),
      ),
    ).called(1);
  });

  test('updateBatch should set loaded status when usecase succeeds', () async {
    // Arrange
    when(
      () => mockUpdateBatchUsecase.call(any()),
    ).thenAnswer((_) async => const Right(true));

    // Act
    await container
        .read(batchViewModelProvider.notifier)
        .updateBatch('batch-1', '36-B', 'active');

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.loaded);
    verify(
      () => mockUpdateBatchUsecase.call(
        const UpdateBatchUsercaseParams(
          batchId: 'batch-1',
          batchName: '36-B',
          status: 'active',
        ),
      ),
    ).called(1);
  });

  test('updateBatch should set error when usecase fails', () async {
    // Arrange
    const failure = ApiFailure(message: 'failed to update batch');
    when(
      () => mockUpdateBatchUsecase.call(any()),
    ).thenAnswer((_) async => const Left(failure));

    // Act
    await container
        .read(batchViewModelProvider.notifier)
        .updateBatch('batch-1', '36-B', 'active');

    // Assert
    final state = container.read(batchViewModelProvider);
    expect(state.status, BatchStatus.error);
    expect(state.errorMessage, failure.message);
    verify(
      () => mockUpdateBatchUsecase.call(
        const UpdateBatchUsercaseParams(
          batchId: 'batch-1',
          batchName: '36-B',
          status: 'active',
        ),
      ),
    ).called(1);
  });
}
