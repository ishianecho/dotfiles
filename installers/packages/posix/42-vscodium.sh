#!/usr/bin/env bash

pkg_name="vscodium"

vscodium_flatpak_id="com.vscodium.codium"

vscodium_extensions=(
  asvetliakov.vscode-neovim
  eamodio.gitlens
  anthropic.claude-code
  GitHub.vscode-pull-request-github
  sainnhe.everforest
  golang.go
  redhat.java
  redhat.vscode-xml
  redhat.vscode-yaml
  Vue.volar
  helm-ls.helm-ls
  zxh404.vscode-proto3
  sumneko.lua
  mads-hartmann.bash-ide-vscode
  astral-sh.ty
  charliermarsh.ruff
  tekumara.typos-vscode
  shiben.vscode-sqls-next
)

vscodium_cli() {
  if command -v codium >/dev/null 2>&1; then
    codium "$@"
  else
    flatpak run "$vscodium_flatpak_id" "$@"
  fi
}

install_vscodium() {
  if ! check_installed codium && ! flatpak info "$vscodium_flatpak_id" >/dev/null 2>&1; then
    try_package_manager vscodium ||
      install_via_flatpak "$vscodium_flatpak_id" ||
      echo "Warning: Could not install vscodium." >&2
  fi

  command -v codium >/dev/null 2>&1 ||
    flatpak info "$vscodium_flatpak_id" >/dev/null 2>&1 || {
      echo "Skipping vscodium extensions: codium not found" >&2
      return 0
    }

  local installed ext
  installed="$(vscodium_cli --list-extensions 2>/dev/null || true)"
  for ext in "${vscodium_extensions[@]}"; do
    if printf '%s\n' "$installed" | grep -qx "$ext"; then
      continue
    fi
    vscodium_cli --install-extension "$ext" >/dev/null 2>&1 ||
      echo "Warning: failed to install extension: $ext" >&2
  done
}

install_vscodium
