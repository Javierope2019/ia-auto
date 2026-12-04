#!/bin/bash
exec > /root/autoia.log 2>&1
export DEBIAN_FRONTEND=noninteractive
apt-get update && apt-get install -y curl git nano tmux pciutils
command -v ollama || curl -fsSL https://ollama.com/install.sh | sh
OLLAMA_CONTEXT_LENGTH=32768 OLLAMA_HOST=127.0.0.1 nohup ollama serve > /root/ollama.log 2>&1 &
sleep 8
ollama pull qwen3-coder:30b
[ -x /root/.opencode/bin/opencode ] || curl -fsSL https://opencode.ai/install | bash
grep -q opencode/bin /root/.bashrc || echo 'export PATH=$HOME/.opencode/bin:$PATH' >> /root/.bashrc
mkdir -p /root/.config/opencode
cat > /root/.config/opencode/opencode.json << 'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "Ollama (Vast)",
      "options": { "baseURL": "http://localhost:11434/v1" },
      "models": { "qwen3-coder:30b": { "name": "Qwen3 Coder 30B" } }
    }
  },
  "model": "ollama/qwen3-coder:30b"
}
EOF
git config --global user.name "Javier"
git config --global user.email "javierope2019@gmail.com"
if [ -n "$GITHUB_TOKEN" ] && [ -n "$GITHUB_REPO" ] && [ ! -d /root/proyecto/.git ]; then
  git clone "https://Javierope2019:${GITHUB_TOKEN}@github.com/Javierope2019/${GITHUB_REPO}.git" /root/proyecto
fi
mkdir -p /root/proyecto && cd /root/proyecto && { [ -d .git ] || git init; }
cat > /root/guardar.sh << 'EOF'
cd /root/proyecto && git add -A && git commit -qm "autoguardado $(date)" ; git push -q origin HEAD 2>/dev/null
EOF
cat > /root/vigilante.sh << 'EOF'
inactivo=0
while true; do
  sleep 60
  bash /root/guardar.sh
  if [ "$(who | wc -l)" -eq 0 ] && ! ss -tn state established | grep -q ':22 '; then
    inactivo=$((inactivo+1))
  else
    inactivo=0
  fi
  if [ "$inactivo" -ge 30 ]; then
    bash /root/guardar.sh
    curl -s -X PUT -H "Authorization: Bearer $CONTAINER_API_KEY" -H "Content-Type: application/json" \
      -d '{"state":"stopped"}' "https://console.vast.ai/api/v0/instances/$CONTAINER_ID/"
  fi
done
EOF
nohup bash /root/vigilante.sh > /root/vigilante.log 2>&1 &
cat >> /root/.bashrc << 'EOF'
if [ -f /root/LISTO ]; then cd /root/proyecto && opencode; else echo "Preparando la IA... mira el progreso con: tail -f /root/autoia.log"; fi
EOF
touch /root/LISTO
