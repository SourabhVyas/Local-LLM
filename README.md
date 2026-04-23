# Local-LLM

Local-LLM is a Windows desktop app that runs a local chatbot using:

- Flutter desktop UI (Windows executable)
- Go backend API (`/chat`, `/clear`, `/settings`)
- `llama.cpp` server (`llama-server.exe`) with a GGUF model

This repository does not ship with model weights or full `llama.cpp` runtime binaries. You must download and place them as described below.

## Component Docs

- Frontend guide: [frontend/local_llm/README.md](frontend/local_llm/README.md)
- Backend guide: [backend/README.md](backend/README.md)

## Quick Start (Windows)

1. Download llama.cpp Windows CUDA binaries from `https://github.com/ggml-org/llama.cpp/releases` and put them in `servers/llama-b8864-bin-win-cuda-13.1-x64` (must include `llama-server.exe`).
2. Download the GGUF model to `models`:

```powershell
curl.exe -L "https://huggingface.co/bartowski/Phi-3-mini-4k-instruct-GGUF/resolve/main/Phi-3-mini-4k-instruct-Q4_K_M.gguf?download=true" -o "models/phi-3-mini.Q4_K_M.gguf"
New-Item -ItemType Directory -Force "release\models" | Out-Null
Copy-Item -Force "models\phi-3-mini.Q4_K_M.gguf" "release\models\phi-3-mini.Q4_K_M.gguf"
```
3. Build backend:

```powershell
Set-Location backend
go build -o ..\release\local_llm-backend.exe .
```

4. Build frontend:

```powershell
Set-Location ..\frontend\local_llm
flutter pub get
flutter build windows
```

5. Assemble release:

```powershell
Set-Location ..\..
Copy-Item -Recurse -Force frontend\local_llm\build\windows\x64\runner\Release\* release\
New-Item -ItemType Directory -Force release\llama | Out-Null
Copy-Item -Recurse -Force servers\llama-b8864-bin-win-cuda-13.1-x64\* release\llama\
New-Item -ItemType Directory -Force release\models | Out-Null
Copy-Item -Force models\phi-3-mini.Q4_K_M.gguf release\models\phi-3-mini.Q4_K_M.gguf
```

6. Run:

```powershell
Set-Location release
.\local_llm.exe
```

## Prerequisites

- Windows 10/11
- Flutter SDK (with Windows desktop support enabled)
- Visual Studio C++ build tools (for Flutter Windows build)
- Go (1.22+ recommended)

## Repository Layout

Key folders:

- `frontend/local_llm`: Flutter app source
- `backend`: Go backend source
- `servers/llama-b8864-bin-win-cuda-13.1-x64`: place where llama.cpp CUDA runtime archive/content is kept
- `models`: place where GGUF model file is kept
- `release`: final runnable distribution folder

## 1) Download and Set Up llama.cpp Runtime

1. Download a Windows llama.cpp binary package (CUDA build) from llama.cpp releases:

   - `https://github.com/ggml-org/llama.cpp/releases`
   - Choose the Windows CUDA archive that matches this repo's folder naming (`llama-b8864-bin-win-cuda-13.1-x64`).
2. Extract it and copy its contents into:
	- `servers/llama-b8864-bin-win-cuda-13.1-x64`
3. Ensure this file exists after extraction:
	- `servers/llama-b8864-bin-win-cuda-13.1-x64/llama-server.exe`

For final app packaging, you will copy these runtime files into `release/llama`.

## 2) Download and Set Up GGUF Model

1. Download a GGUF model from Hugging Face (or another GGUF source).
	- Example model page: `https://huggingface.co/bartowski/Phi-3-mini-4k-instruct-GGUF`
	- One-command download:

```powershell
curl.exe -L "https://huggingface.co/bartowski/Phi-3-mini-4k-instruct-GGUF/resolve/main/Phi-3-mini-4k-instruct-Q4_K_M.gguf?download=true" -o "models/phi-3-mini.Q4_K_M.gguf"
```
2. Place the file in:
	- `models/`
	- `release/models/`
3. Current code expects this exact filename:
	- `models/phi-3-mini.Q4_K_M.gguf`
	- `release/models/phi-3-mini.Q4_K_M.gguf`

If you use a different file name, update the model path in:

- `frontend/local_llm/lib/services/backend_service.dart`

## 3) Build Go Backend EXE

From repository root:

```powershell
Set-Location backend
go build -o ..\release\local_llm-backend.exe .
```

Output required:

- `release/local_llm-backend.exe`

## 4) Build Flutter Windows EXE

From repository root:

```powershell
Set-Location frontend\local_llm
flutter pub get
flutter build windows
```

Flutter output folder:

- `frontend/local_llm/build/windows/x64/runner/Release`

## 5) Assemble the Final `release` Folder

Prepare this structure:

```text
Local-LLM/
  models/
	 phi-3-mini.Q4_K_M.gguf
  release/
	 models/
		phi-3-mini.Q4_K_M.gguf
	 local_llm.exe                    <- from Flutter Release output
	 local_llm-backend.exe            <- from Go build
	 data/                            <- from Flutter Release output
	 flutter_windows.dll              <- from Flutter Release output
	 *.dll                            <- Flutter/plugin DLLs from Release output
	 llama/
		llama-server.exe
		...                            <- other llama.cpp runtime files
```

Copy commands (example):

```powershell
# from repo root
Copy-Item -Recurse -Force frontend\local_llm\build\windows\x64\runner\Release\* release\
New-Item -ItemType Directory -Force release\llama | Out-Null
Copy-Item -Recurse -Force servers\llama-b8864-bin-win-cuda-13.1-x64\* release\llama\
New-Item -ItemType Directory -Force release\models | Out-Null
Copy-Item -Force models\phi-3-mini.Q4_K_M.gguf release\models\phi-3-mini.Q4_K_M.gguf
```

Alternative layout (if you prefer to keep Flutter's `runner/Release` folder intact):

```text
Local-LLM/
	release/
		local_llm-backend.exe
		models/
			phi-3-mini.Q4_K_M.gguf
		Release/
			local_llm.exe
			data/
			flutter_windows.dll
			*.dll
			llama/
				llama-server.exe
				...
```

In this layout, keep the model under `release/models` and `llama` under `release/Release/llama` so relative paths still resolve from the executable location.

## 6) Run the App

Start the Flutter desktop executable from `release`:

```powershell
Set-Location release
.\local_llm.exe
```

If using the alternative layout above, start:

```powershell
Set-Location release\Release
.\local_llm.exe
```

When the app starts, it launches:

- `release/llama/llama-server.exe` on port `8080`
- `release/local_llm-backend.exe` on port `8081`

Then you can chat in the UI.

## Notes and Troubleshooting

- If model loading fails, verify model path and filename in both `models` and `release/models`.
- If `llama-server.exe` fails to start, verify `release/llama` contains all required runtime files.
- If Flutter EXE opens but chat fails, ensure `local_llm-backend.exe` exists in `release`.
- GPU offload is currently hardcoded as `-ngl 99` in Flutter backend launcher. On systems without compatible GPU support, adjust flags in `frontend/local_llm/lib/services/backend_service.dart`.

