# Project Launcher

One-command setup and start for this JavaScript project. The launcher script will:

1. Check that **Node.js** is installed, and install it if missing
2. Check that **Ollama** is installed, and install it if missing
3. Start the Ollama server (if it isn't already running)
4. Download the **llama3.2** model (if you don't already have it)
5. Install project dependencies (`npm install`) on first run
6. Start the project with `npm run dev`

## Requirements

| System | What you need |
| --- | --- |
| macOS | [Homebrew](https://brew.sh) |
| Linux | `curl` and `sudo` access (Debian/Ubuntu, Fedora, or Arch) |
| Windows | `winget` (included with Windows 10/11; otherwise install "App Installer" from the Microsoft Store) |

You also need an internet connection for the first run. The llama3.2 model is a few GB, so the first start can take a while.

## Quick Start

Open a terminal in the project folder (the one containing `package.json`) and run the command for your system.

### macOS / Linux

```bash
chmod +x start.sh
./start.sh
```

### Windows (PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1
```

On later runs everything is already installed, so the script just checks and starts the project quickly.

### Chat UI

Once the project is started go to your browser and run

```url
http://localhost:3000/
```

### Available API

1. API to send your prompt to the model and recieve response in a go.

```url
curl -X POST http://localhost:3000/api/chat \
     -H "Content-Type: application/json" \
     -d '{"message": "Explain water cycle"}'
```

2. API to send your prompt to the model and recieve response in a stream

```url
curl -X POST http://localhost:3000/api/chat/stream \
     -H "Content-Type: application/json" \
     -d '{"message": "Explain water cycle"}'
```