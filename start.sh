#!/usr/bin/env bash
# Usage: chmod +x start.sh && ./start.sh
# Run this from your project folder (where package.json is).

set -e

MODEL="llama3.2"
START_CMD="npm run dev"   # change to e.g. "node index.js" or "npm run dev"

have() { command -v "$1" >/dev/null 2>&1; }

# ---------- 1. Node.js ----------
echo "==> Checking Node.js..."
if have node; then
  echo "Node found: $(node -v)"
else
  echo "Node not found. Installing..."
  if [[ "$OSTYPE" == "darwin"* ]]; then
    have brew || { echo "Homebrew is required on macOS: https://brew.sh"; exit 1; }
    brew install node
  elif have apt-get; then
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt-get install -y nodejs
  elif have dnf; then
    curl -fsSL https://rpm.nodesource.com/setup_lts.x | sudo bash -
    sudo dnf install -y nodejs
  elif have pacman; then
    sudo pacman -Sy --noconfirm nodejs npm
  else
    echo "Unsupported system. Please install Node.js manually: https://nodejs.org"
    exit 1
  fi
  echo "Node installed: $(node -v)"
fi

# ---------- 2. Ollama ----------
echo "==> Checking Ollama..."
if have ollama; then
  echo "Ollama found: $(ollama --version 2>/dev/null | head -n1)"
else
  echo "Ollama not found. Installing..."
  if [[ "$OSTYPE" == "darwin"* ]]; then
    have brew || { echo "Homebrew is required on macOS: https://brew.sh"; exit 1; }
    brew install ollama
  else
    curl -fsSL https://ollama.com/install.sh | sh
  fi
fi

# Make sure the Ollama server is running
if ! curl -s http://localhost:11434 >/dev/null 2>&1; then
  echo "Starting Ollama server..."
  nohup ollama serve >/tmp/ollama.log 2>&1 &
  for i in {1..20}; do
    curl -s http://localhost:11434 >/dev/null 2>&1 && break
    sleep 1
  done
fi

# ---------- 3. Model ----------
echo "==> Preparing model: $MODEL"
if ollama list | grep -q "^$MODEL"; then
  echo "$MODEL already downloaded."
else
  ollama pull "$MODEL"
fi

# ---------- 4. Run the project ----------
echo "==> Starting your project..."
if [ ! -d node_modules ] && [ -f package.json ]; then
  npm install
fi
$START_CMD