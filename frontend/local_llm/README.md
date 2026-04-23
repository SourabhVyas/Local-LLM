# local_llm Frontend (Flutter)

This folder contains the Windows desktop UI for Local-LLM.

## Build

From repository root:

```powershell
Set-Location frontend\local_llm
flutter pub get
flutter build windows
```

Build output:

- `frontend/local_llm/build/windows/x64/runner/Release`

## Packaging Into Final Release

Copy all files from Flutter `runner/Release` into repository `release` folder:

```powershell
Copy-Item -Recurse -Force frontend\local_llm\build\windows\x64\runner\Release\* ..\..\release\
```

Required runtime expectations in app code:

- Flutter EXE runs from `release`
- Go backend EXE is at `release/local_llm-backend.exe`
- llama runtime is at `release/llama/llama-server.exe`
- model file should be present in both:
	- `models/phi-3-mini.Q4_K_M.gguf` (for debugging)
	- `release/models/phi-3-mini.Q4_K_M.gguf` (for release)

Use CUDA llama binaries from:

- `https://github.com/ggml-org/llama.cpp/releases`
- Place extracted files in `servers/llama-b8864-bin-win-cuda-13.1-x64`, then copy to `release/llama` during packaging.

Example GGUF download command:

```powershell
curl.exe -L "https://huggingface.co/bartowski/Phi-3-mini-4k-instruct-GGUF/resolve/main/Phi-3-mini-4k-instruct-Q4_K_M.gguf?download=true" -o "models/phi-3-mini.Q4_K_M.gguf"
New-Item -ItemType Directory -Force "release\models" | Out-Null
Copy-Item -Force "models\phi-3-mini.Q4_K_M.gguf" "release\models\phi-3-mini.Q4_K_M.gguf"
```

## Note

- `lib/services/backend_service.dart`: launches `llama-server.exe` and `local_llm-backend.exe`, and sets model/llama startup args.

