#!/usr/bin/env bash

pkg_name="emacs"

install_emacs() {
  if check_installed emacs; then
    return 0
  fi

  try_package_manager emacs ||
    echo "Warning: Could not install emacs automatically." >&2
}

install_emacs
