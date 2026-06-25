import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/core/services/hive/hive_service.dart';
import 'package:lost_n_found/features/batch/data/datasources/batch_datasource.dart';
import 'package:lost_n_found/features/batch/data/models/batch_hive_model.dart';

final batchDataLocalSourceProvider = Provider<BatchLocalDatasource>((ref) {
  return BatchLocalDatasource(hiveService: ref.read(hiveServiceProvider));
});

class BatchLocalDatasource implements IBatchDatasource {
  // Dependency injection
  final HiveService _hiveService;

  BatchLocalDatasource({required HiveService hiveService})
    : _hiveService = hiveService;
  @override
  Future<bool> createBatch(BatchHiveModel entity) async {
    try {
      await _hiveService.createBatch(entity);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteBatch(String batchId) async {
    try {
      await _hiveService.deleteBatch(batchId);
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<BatchHiveModel>> getAllBatches() async {
    try {
      return _hiveService.getAllBatches();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<BatchHiveModel> getBatchById(String batchId) async {
    final batch = _hiveService.getBatchById(batchId);
    if (batch == null) {
      throw Exception('Batch not found');
    }
    return batch;
  }

  @override
  Future<bool> updateBatch(BatchHiveModel entity) async {
    try {
      await _hiveService.updateBatch(entity);
      return true;
    } catch (e) {
      return false;
    }
  }
}
