import 'dart:io';

/// Service for managing backend processes (llama-server and Go backend)
class BackendService {
  Process? _llamaProcess;
  Process? _backendProcess;

  Process? get llamaProcess => _llamaProcess;
  Process? get backendProcess => _backendProcess;

  /// Starts both llama-server and Go backend processes
  Future<void> startBackends() async {
    final appDir = File(Platform.resolvedExecutable).parent.path;

    try {
      _llamaProcess = await Process.start('$appDir\\llama\\llama-server.exe', [
        '-m',
        '$appDir\\..\\models\\phi-3-mini.Q4_K_M.gguf',
        '--port',
        '8080',
        '--host',
        '0.0.0.0',
        '-ngl',
        '99',
      ]);
      print('llama-server started');
    } catch (e) {
      print('Failed to start llama-server: $e');
    }

    try {
      _backendProcess = await Process.start('$appDir\\local_llm-backend.exe', []);
      print('Go backend started');
    } catch (e) {
      print('Failed to start Go backend: $e');
    }

    // Wait for backends to be ready
    await Future.delayed(const Duration(seconds: 3));
  }

  /// Stops both backend processes
  void stopBackends() {
    _llamaProcess?.kill();
    _backendProcess?.kill();
  }
}
