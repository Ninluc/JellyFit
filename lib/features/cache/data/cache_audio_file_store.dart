import 'dart:io';

import 'package:flutter/services.dart';

import '../domain/audio_file_store.dart';

class CacheAudioFileStore implements AudioFileStore {
  CacheAudioFileStore({SafFileChannel? safChannel})
    : _safChannel = safChannel ?? const _MethodChannelSafFileChannel();

  final SafFileChannel _safChannel;

  @override
  Future<String> saveStream({
    required String cacheLocation,
    required String itemId,
    required String extension,
    required Stream<List<int>> bytes,
    required int? expectedBytes,
  }) async {
    final safeId = itemId.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final safeExtension = _safeExtension(extension);
    final fileName = '$safeId.$safeExtension';
    final locationUri = Uri.tryParse(cacheLocation);
    if (locationUri?.scheme == 'content') {
      return _saveSafStream(
        treeUri: cacheLocation,
        fileName: fileName,
        extension: safeExtension,
        bytes: bytes,
        expectedBytes: expectedBytes,
      );
    }

    final path = locationUri?.scheme == 'file'
        ? locationUri!.toFilePath()
        : cacheLocation;
    final directory = Directory(path);
    await directory.create(recursive: true);
    final temporaryFile = File('${directory.path}/$fileName.part');
    final completedFile = File('${directory.path}/$fileName');
    final sink = temporaryFile.openWrite();
    var receivedBytes = 0;

    try {
      await for (final chunk in bytes) {
        receivedBytes += chunk.length;
        sink.add(chunk);
      }
      await sink.flush();
      await sink.close();
      _verifyLength(receivedBytes, expectedBytes);
      if (receivedBytes == 0) {
        throw const FormatException('Jellyfin returned an empty audio file.');
      }
      if (await completedFile.exists()) {
        await completedFile.delete();
      }
      final savedFile = await temporaryFile.rename(completedFile.path);
      return savedFile.uri.toString();
    } catch (_) {
      await sink.close();
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
      rethrow;
    }
  }

  Future<String> _saveSafStream({
    required String treeUri,
    required String fileName,
    required String extension,
    required Stream<List<int>> bytes,
    required int? expectedBytes,
  }) async {
    final mimeType = _mimeType(extension);
    final temporaryUri = await _safChannel.beginWrite(
      treeUri: treeUri,
      fileName: '$fileName.part',
      mimeType: mimeType,
    );
    var receivedBytes = 0;

    try {
      await for (final chunk in bytes) {
        receivedBytes += chunk.length;
        await _safChannel.writeChunk(temporaryUri, Uint8List.fromList(chunk));
      }
      _verifyLength(receivedBytes, expectedBytes);
      if (receivedBytes == 0) {
        throw const FormatException('Jellyfin returned an empty audio file.');
      }
      return await _safChannel.finishWrite(temporaryUri, fileName);
    } catch (_) {
      await _safChannel.abortWrite(temporaryUri);
      rethrow;
    }
  }

  @override
  Future<void> delete(String audioUri) async {
    final uri = Uri.parse(audioUri);
    if (uri.scheme == 'content') {
      await _safChannel.delete(audioUri);
      return;
    }
    final path = uri.scheme == 'file' ? uri.toFilePath() : audioUri;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<bool> exists(String audioUri) async {
    final uri = Uri.parse(audioUri);
    if (uri.scheme == 'content') {
      return _safChannel.exists(audioUri);
    }
    final path = uri.scheme == 'file' ? uri.toFilePath() : audioUri;
    return File(path).exists();
  }

  static String _safeExtension(String value) {
    final extension = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return extension.isEmpty ? 'audio' : extension;
  }

  static String _mimeType(String extension) {
    return switch (extension) {
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4',
      'aac' => 'audio/aac',
      'flac' => 'audio/flac',
      'ogg' || 'opus' => 'audio/ogg',
      'wav' => 'audio/wav',
      _ => 'application/octet-stream',
    };
  }

  static void _verifyLength(int receivedBytes, int? expectedBytes) {
    if (expectedBytes != null && receivedBytes != expectedBytes) {
      throw const FormatException('Downloaded audio size did not match.');
    }
  }
}

class _MethodChannelSafFileChannel implements SafFileChannel {
  const _MethodChannelSafFileChannel();

  static const _channel = MethodChannel('jellyfit/cache_storage');

  @override
  Future<String> beginWrite({
    required String treeUri,
    required String fileName,
    required String mimeType,
  }) async {
    final uri = await _channel.invokeMethod<String>('beginWrite', {
      'treeUri': treeUri,
      'fileName': fileName,
      'mimeType': mimeType,
    });
    if (uri == null) {
      throw PlatformException(
        code: 'cache_write_failed',
        message: 'The selected folder did not create an audio file.',
      );
    }
    return uri;
  }

  @override
  Future<void> writeChunk(String documentUri, Uint8List bytes) async {
    await _channel.invokeMethod<void>('writeChunk', {
      'documentUri': documentUri,
      'bytes': bytes,
    });
  }

  @override
  Future<String> finishWrite(String documentUri, String finalName) async {
    final uri = await _channel.invokeMethod<String>('finishWrite', {
      'documentUri': documentUri,
      'finalName': finalName,
    });
    if (uri == null) {
      throw PlatformException(
        code: 'cache_write_failed',
        message: 'The selected folder could not finish writing the audio file.',
      );
    }
    return uri;
  }

  @override
  Future<void> abortWrite(String documentUri) async {
    await _channel.invokeMethod<void>('abortWrite', {
      'documentUri': documentUri,
    });
  }

  @override
  Future<void> delete(String documentUri) async {
    await _channel.invokeMethod<void>('delete', {'documentUri': documentUri});
  }

  @override
  Future<bool> exists(String documentUri) async {
    return await _channel.invokeMethod<bool>('exists', {
          'documentUri': documentUri,
        }) ??
        false;
  }
}
