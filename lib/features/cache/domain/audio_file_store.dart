import 'dart:typed_data';

abstract interface class AudioFileStore {
  Future<String> saveStream({
    required String cacheLocation,
    required String itemId,
    required String extension,
    required Stream<List<int>> bytes,
    required int? expectedBytes,
  });

  Future<void> delete(String audioUri);

  Future<bool> exists(String audioUri);
}

abstract interface class SafFileChannel {
  Future<String> beginWrite({
    required String treeUri,
    required String fileName,
    required String mimeType,
  });

  Future<void> writeChunk(String documentUri, Uint8List bytes);

  Future<String> finishWrite(String documentUri, String finalName);

  Future<void> abortWrite(String documentUri);

  Future<void> delete(String documentUri);

  Future<bool> exists(String documentUri);
}
