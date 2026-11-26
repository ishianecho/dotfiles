#!/usr/bin/env bash

pkg_name="fcitx5"

install_fcitx5() {
  local packages=()
  local item
  for item in fcitx5 fcitx5-chinese-addons fcitx5-rime librime; do
    check_installed "$item" || packages+=("$item")
  done

  if [ ${#packages[@]} -gt 0 ]; then
    try_package_manager "${packages[@]}" ||
      echo "Warning: Could not install fcitx5 automatically. Install fcitx5, fcitx5-chinese-addons, fcitx5-rime, and librime manually if needed." >&2
  else
    echo "fcitx5, Chinese input, and Rime are already installed"
  fi

  if [ "$os" != "linux" ]; then
    return 0
  fi

  local rime_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/rime"
  if [ -f "$rime_dir/rime_frost.schema.yaml" ]; then
    echo "rime-frost is already installed"
    return 0
  fi

  echo "Installing rime-frost schemas (白霜拼音)..."
  mkdir -p "$rime_dir" ||
    return 0
  download_extract "https://github.com/gaboolic/rime-frost/releases/latest/download/rime-frost-schemas.zip" "$rime_dir" ||
    echo "Warning: Could not install rime-frost. Redeploy fcitx5 after installing it manually into $rime_dir." >&2

  return 0
}

install_fcitx5
