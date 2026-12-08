#!/bin/zsh

set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

echo "Creating nvim venv"
uv venv --allow-existing --python 3.11 $HOME/.nvim_venv

echo "Installing nvim venv packages"
uv pip install --python $HOME/.nvim_venv/bin/python pynvim
