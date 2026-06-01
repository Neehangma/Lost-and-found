import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/core/error/failures.dart';
import 'package:lost_n_found/core/usecases/app_usecase.dart';
import 'package:lost_n_found/features/batch/data/repositories/batch_repository.dart';
import 'package:lost_n_found/features/batch/domain/entities/batch_entity.dart';
import 'package:lost_n_found/features/batch/domain/repositories/batch_repositories.dart';

class UpdateBatchUsercaseParams extends Equatable {
  final String batchId;
  final String batchName;
  final String? status;

  UpdateBatchUsercaseParams({
    required this.batchId,
    required this.batchName,
    this.status,
  });

  @override
  // TODO: implement props
  List<Object?> get props => [batchId, batchName, status];
}

final updateBatchUsecaseProvider = Provider<UpdateBatchUsercase>((ref) {
  return UpdateBatchUsercase(
    batchRepository: ref.read(batchRepositoryProvider),
  ); 
});

// usecase
class UpdateBatchUsercase
    implements UsecaseWithParams<bool, UpdateBatchUsercaseParams> {
  final IBatchRepository _batchRepository;

  UpdateBatchUsercase({required IBatchRepository batchRepository})
    : _batchRepository = batchRepository;
  @override
  Future<Either<Failure, bool>> call(UpdateBatchUsercaseParams params) {
    BatchEntity batchEntity = BatchEntity(
      batchName: params.batchName,
      batchId: params.batchId,
      status: params.status,
    );

    return _batchRepository.updateBatch(batchEntity);
  }
}
