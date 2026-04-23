# local_llm Backend (Go)

This folder contains the Go HTTP backend used by the Flutter desktop app.

## Endpoints

- `POST /chat`: streams LLM responses
- `POST /clear`: clears conversation state
- `POST /settings`: updates temperature/system prompt

Default listen address:

- `:8081`

## Build EXE

From repository root:

```powershell
Set-Location backend
go build -o ..\release\local_llm-backend.exe .
```

Output file:

- `release/local_llm-backend.exe`

## Local Dev Run (Optional)

From `backend`:

```powershell
go run .
```

The backend expects a llama-compatible API at:

- `http://localhost:8080/v1/chat/completions`

In packaged desktop usage, Flutter starts both:

- `llama-server.exe` (port 8080)
- this backend EXE (port 8081)
