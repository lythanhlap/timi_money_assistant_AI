import '../../../transactions/data/models/transaction_model.dart';
import '../datasources/voice_remote_datasource.dart';
import '../models/create_voice_transaction_request.dart';
import '../models/parse_voice_request.dart';
import '../models/voice_input_model.dart';

class VoiceRepository {
  final VoiceRemoteDataSource remoteDataSource;

  const VoiceRepository(this.remoteDataSource);

  Future<VoiceInputModel> parseVoice(String transcript) {
    return remoteDataSource.parseVoice(
      ParseVoiceRequest(transcript: transcript),
    );
  }

  Future<TransactionModel> createTransactionFromVoice(
    CreateVoiceTransactionRequest request,
  ) {
    return remoteDataSource.createTransactionFromVoice(request);
  }

  Future<List<VoiceInputModel>> getHistory() {
    return remoteDataSource.getHistory();
  }

  Future<VoiceInputModel> getDetail(int id) {
    return remoteDataSource.getDetail(id);
  }
}
