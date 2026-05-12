#!/usr/bin/env bash
set -e

BACKUP_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Usando backup em: $BACKUP_DIR"

echo "Atualizando sistema..."
sudo dnf update -y

echo "Restaurando repositórios DNF..."
if [ -d "$BACKUP_DIR/dnf-repos" ]; then
  sudo cp "$BACKUP_DIR"/dnf-repos/*.repo /etc/yum.repos.d/ 2>/dev/null || true
  sudo dnf clean all
  sudo dnf makecache
fi

echo "Instalando pacotes RPM/DNF..."
if [ -f "$BACKUP_DIR/pacotes-rpm.txt" ]; then
  while read -r pacote; do
    [ -z "$pacote" ] && continue
    sudo dnf install -y "$pacote" || true
  done < "$BACKUP_DIR/pacotes-rpm.txt"
fi

echo "Instalando Flatpak e Flathub..."
sudo dnf install -y flatpak || true

if ! flatpak remote-list | grep -q flathub; then
  flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
fi

echo "Instalando apps Flatpak..."
if [ -f "$BACKUP_DIR/flatpaks.txt" ]; then
  while read -r app; do
    [ -z "$app" ] && continue
    flatpak install -y flathub "$app" || true
  done < "$BACKUP_DIR/flatpaks.txt"
fi

echo "Restaurando configurações do usuário..."
if [ -d "$BACKUP_DIR/home/.config" ]; then
  cp -r "$BACKUP_DIR/home/.config" "$HOME/"
fi

if [ -d "$BACKUP_DIR/home/applications" ]; then
  mkdir -p "$HOME/.local/share"
  cp -r "$BACKUP_DIR/home/applications" "$HOME/.local/share/"
fi

cp "$BACKUP_DIR/home/.bashrc" "$HOME/" 2>/dev/null || true
cp "$BACKUP_DIR/home/.zshrc" "$HOME/" 2>/dev/null || true
cp "$BACKUP_DIR/home/.gitconfig" "$HOME/" 2>/dev/null || true
cp "$BACKUP_DIR/home/.profile" "$HOME/" 2>/dev/null || true

echo "Instalando extensões do VS Code..."
if command -v code >/dev/null 2>&1 && [ -f "$BACKUP_DIR/vscode-extensions.txt" ]; then
  while read -r ext; do
    [ -z "$ext" ] && continue
    code --install-extension "$ext" || true
  done < "$BACKUP_DIR/vscode-extensions.txt"
fi

echo "Backup restaurado."
echo "Reinicie a máquina."

