import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lost_n_found/features/batch/domain/usecases/create_batch_usecase.dart';
import 'package:lost_n_found/features/batch/domain/usecases/get_all_batch_usecase.dart';
import 'package:lost_n_found/features/batch/domain/usecases/update_batch_usecase.dart';
import 'package:lost_n_found/features/batch/presentation/state/batch_state.dart';

final batchViewModelProvider = NotifierProvider<BatchViewModel,BatchState>((){
  return BatchViewModel();
});

class BatchViewModel extends Notifier<BatchState>{
  late final GetAllBatchUseCase _getAllBatchesUsecase;
  late final CreateBatchUsecase _createBatchUsecase;
  late final UpdateBatchUsecase _updateBatchUsecase;
  @override
  BatchState build() {
    // initialization
    _getAllBatchesUsecase = ref.read(getAllBatchUseCaseProvider);
    _createBatchUsecase = ref.read(createBatchUseCaseProvider);
    _updateBatchUsecase = ref.read(updateBatchUseCaseProvide);
    return BatchState();
  }

  Future<void> getAllBatches() async{
    state = state.copyWith(status: BatchStatus.loading);
    final result = await _getAllBatchesUsecase();

    result.fold((left){
      return state = state.copyWith(
          status: BatchStatus.error,
          errorMessage: left.message
      );
    },(batches){
      state = state.copyWith(
        status: BatchStatus.loaded,
        batches: batches,
      );

    });
  }

  Future<void> createBatch(String batchName) async{
    // progressbar lai ghumaune
    state = state.copyWith(status: BatchStatus.loading);

    final params = CreateBatchUsecaseParams(batchName: batchName);
    final result= await _createBatchUsecase(params);

    result.fold((left){
      return state = state.copyWith(
        status: BatchStatus.error,
        errorMessage: left.message
      );
    }, (right){
      state = state.copyWith(status: BatchStatus.loaded);

    });
  }
}