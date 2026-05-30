class ParseVoiceRequest {
  final String transcript;

  const ParseVoiceRequest({required this.transcript});

  Map<String, dynamic> toJson() {
    return {'transcript': transcript};
  }
}
