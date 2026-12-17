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

## Changing How the Project Starts

By default the script runs `npm run dev`. To use a different command, edit the line near the top of the script:

- `start.sh`: `START_CMD="npm run dev"`
- `start.ps1`: `$StartCmd = "npm run dev"`

For example, change it to `npm start` or `node index.js`.

## Changing the Model

The model is set at the top of each script (`MODEL` in `start.sh`, `$Model` in `start.ps1`). Replace `llama3.2` with any model from the [Ollama library](https://ollama.com/library).

## Using Ollama from Your Code

While the project runs, Ollama listens at `http://localhost:11434`. Example call:

```js
const res = await fetch("http://localhost:11434/api/generate", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({
    model: "llama3.2",
    prompt: "Hello!",
    stream: false,
  }),
});
const data = await res.json();
console.log(data.response);
```

To chat with the model directly in the terminal instead, run:

```bash
ollama run llama3.2
```

## Troubleshooting

- **"Node/Ollama installed, please reopen the terminal" (Windows):** The PATH hasn't refreshed yet. Close the terminal, open a new one, and run the script again.
- **Permission denied (macOS/Linux):** Run `chmod +x start.sh` first.
- **Script is blocked (Windows):** Use the `-ExecutionPolicy Bypass` command shown above.
- **Ollama doesn't respond:** Start it manually with `ollama serve`, then run the script again. On Linux/macOS the script writes server logs to `/tmp/ollama.log`.
- **A download failed or was interrupted:** Run the script again. It will resume where it left off.
- **Port 11434 already in use:** Ollama is probably already running, which is fine and needs no action.