import 'package:dio/dio.dart';

import '../../../transactions/data/models/transaction_model.dart';
import '../models/create_voice_transaction_request.dart';
import '../models/parse_voice_request.dart';
import '../models/voice_input_model.dart';

class VoiceRemoteDataSource {
  final Dio dio;

  const VoiceRemoteDataSource(this.dio);

  Future<VoiceInputModel> parseVoice(ParseVoiceRequest request) async {
    final response = await dio.post(
      '/voice/parse',
      data: request.toJson(),
    );

    return VoiceInputModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  Future<TransactionModel> createTransactionFromVoice(
    CreateVoiceTransactionRequest request,
  ) async {
    final response = await dio.post(
      '/voice/create-transaction',
      data: request.toJson(),
    );

    final data = response.data['data'] as Map<String, dynamic>;
    return TransactionModel.fromJson(
      data['transaction'] as Map<String, dynamic>,
    );
  }

  Future<List<VoiceInputModel>> getHistory() async {
    final response = await dio.get('/voice');
    final data = response.data['data'] as List<dynamic>;

    return data
        .map((item) => VoiceInputModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<VoiceInputModel> getDetail(int id) async {
    final response = await dio.get('/voice/$id');
    return VoiceInputModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }
}
